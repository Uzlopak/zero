// Count/scan/scatter uses O(experts) SLM, independent of prompt length.
// One WG owns the entire route list, so its shared atomics/barriers need no
// cross-workgroup progress assumption. The inverse map preserves routing-order
// Down partials even though rows within an expert arrive in arbitrary order.
shared uint expert_count[EXPERTS], first_job[EXPERTS], cursor[EXPERTS];
#ifdef INKLING_MOE_GATHER_PACK
shared uint short_prefix[EXPERTS];
#endif
void main() {
    uint lane=gl_LocalInvocationIndex;
    uint rows=min(step.y,COMPACT_ROWS), top=uint(routes.length())/COMPACT_ROWS;
    for (uint e=lane; e<EXPERTS; e+=gl_WorkGroupSize.x) expert_count[e]=0u;
    barrier();
    for (uint slot=lane; slot<rows*top; slot+=gl_WorkGroupSize.x) {
        uint e=routes[slot].expert;
        if (e<EXPERTS) atomicAdd(expert_count[e],1u);
    }
    barrier();
    for (uint e=lane; e<EXPERTS; e+=gl_WorkGroupSize.x) {
        first_job[e]=(expert_count[e]+JOB_ROWS-1u)/JOB_ROWS;
#ifdef INKLING_MOE_GATHER_PACK
        uint tail=expert_count[e]%JOB_ROWS;
        short_prefix[e]=uint(tail>0u && tail<=4u);
#ifdef INKLING_MOE_EPILOGUE_PACK
        // The low/high halves scan <=4/<=2 tails together. Each of the <=512
        // experts contributes at most one tail, so counts cannot carry between halves.
        short_prefix[e]|=uint(tail>0u && tail<=2u)<<16u;
#endif
#endif
    }
    barrier();
    for (uint distance=1u; distance<EXPERTS; distance<<=1u) {
        for (uint e=lane; e<EXPERTS; e+=gl_WorkGroupSize.x)
            cursor[e]=e>=distance ? first_job[e-distance] : 0u;
        barrier();
        for (uint e=lane; e<EXPERTS; e+=gl_WorkGroupSize.x) first_job[e]+=cursor[e];
        barrier();
#ifdef INKLING_MOE_GATHER_PACK
        for (uint e=lane; e<EXPERTS; e+=gl_WorkGroupSize.x)
            cursor[e]=e>=distance ? short_prefix[e-distance] : 0u;
        barrier();
        for (uint e=lane; e<EXPERTS; e+=gl_WorkGroupSize.x) short_prefix[e]+=cursor[e];
        barrier();
#endif
    }
    for (uint e=lane; e<EXPERTS; e+=gl_WorkGroupSize.x) {
        uint tiles=(expert_count[e]+JOB_ROWS-1u)/JOB_ROWS;
        first_job[e]-=tiles;
        cursor[e]=0u;
        for (uint j=0u; j<tiles; ++j) {
            uint base=(first_job[e]+j)*MOE_JOB_WORDS;
            compact.jobs[base]=e;
            compact.jobs[base+1u]=min(JOB_ROWS,expert_count[e]-j*JOB_ROWS);
        }
    }
    barrier();
#ifdef INKLING_MOE_GATHER_PACK
    uint total=first_job[EXPERTS-1u]+(expert_count[EXPERTS-1u]+JOB_ROWS-1u)/JOB_ROWS;
    uint short_count=short_prefix[EXPERTS-1u]&65535u;
    uint full=total-short_count;
#ifdef INKLING_MOE_EPILOGUE_PACK
    uint tiny=short_prefix[EXPERTS-1u]>>16u, medium=short_count-tiny;
    const uint headers=2u;
#else
    const uint headers=1u;
#endif
    // Canonical jobs and inverse packed-row indices remain unchanged. Append
    // [M8 count, optional M4 count, partitioned canonical IDs] after the jobs.
    // The indirect ABI in specialization_ids.hpp assigns one grid to each list.
    if (lane==0u) {
        compact.jobs[total*MOE_JOB_WORDS]=full;
#ifdef INKLING_MOE_EPILOGUE_PACK
        compact.jobs[total*MOE_JOB_WORDS+1u]=medium;
#endif
    }
    for (uint e=lane; e<EXPERTS; e+=gl_WorkGroupSize.x) {
        uint tiles=(expert_count[e]+JOB_ROWS-1u)/JOB_ROWS;
        uint earlier_short=e>0u ? short_prefix[e-1u]&65535u : 0u;
        for (uint j=0u; j<tiles; ++j) {
            bool small=expert_count[e]-j*JOB_ROWS<=4u;
            uint index=small ? full+(short_prefix[e]&65535u)-1u : first_job[e]-earlier_short+j;
#ifdef INKLING_MOE_EPILOGUE_PACK
            if (small) {
                bool two=expert_count[e]-j*JOB_ROWS<=2u;
                uint tiny_prefix=short_prefix[e]>>16u;
                index=two ? full+medium+tiny_prefix-1u
                    : full+(short_prefix[e]&65535u)-tiny_prefix-1u;
            }
#endif
            compact.jobs[total*MOE_JOB_WORDS+headers+index]=first_job[e]+j;
        }
    }
#endif
    for (uint slot=lane; slot<rows*top; slot+=gl_WorkGroupSize.x) {
        uint e=routes[slot].expert;
        if (e>=EXPERTS) {
#ifdef INKLING_MOE_EPILOGUE_PACK
            if (INKLING_MOE_SCATTER_SHAPE(COMPACT_ROWS,top) || (PREFILL_CONFIG & INKLING_MOE_PREFILL_TOKEN_INPUT)!=0u)
                down_state[2u*uint(routes.length())+slot]=NO_SLOT;
#endif
            continue;
        }
        uint position=atomicAdd(cursor[e],1u);
        uint job=first_job[e]+position/JOB_ROWS, within=position%JOB_ROWS;
        compact.jobs[job*MOE_JOB_WORDS+2u+within]=((slot/top)<<16u)|slot;
#ifdef INKLING_MOE_EPILOGUE_PACK
        uint capacity=uint(routes.length());
        down_state[capacity+slot]=0u;
        down_state[2u*capacity+slot]=job*JOB_ROWS+within;
#endif
    }
    barrier();
    if (lane==0u) {
        uint count=first_job[EXPERTS-1u]+(expert_count[EXPERTS-1u]+JOB_ROWS-1u)/JOB_ROWS;
        compact.count=count;
#ifdef INKLING_MOE_GATHER_PACK
        dispatches.gate=uint[3](INTERMEDIATE/32u,full,1u);
        dispatches.down=uint[3](HIDDEN/64u,full,1u);
        uint gather=count*JOB_ROWS;
#ifdef INKLING_MOE_EPILOGUE_PACK
        if (INKLING_MOE_SCATTER_SHAPE(COMPACT_ROWS,top) || (PREFILL_CONFIG & INKLING_MOE_PREFILL_TOKEN_INPUT)!=0u)
            gather=(PREFILL_CONFIG & INKLING_MOE_PREFILL_TOKEN_INPUT)!=0u ? rows : max(count,rows);
#endif
        dispatches.gather=uint[3](gather,1u,1u);
#ifdef INKLING_MOE_EPILOGUE_PACK
        dispatches.short_gate=uint[3](INTERMEDIATE/32u,medium,1u);
        dispatches.short_down=uint[3](HIDDEN/64u,medium,1u);
        dispatches.tiny_gate=uint[3](INTERMEDIATE/32u,tiny,1u);
        dispatches.tiny_down=uint[3](HIDDEN/64u,tiny,1u);
#else
        dispatches.short_gate=uint[3](INTERMEDIATE/32u,count-full,1u);
        dispatches.short_down=uint[3](HIDDEN/64u,count-full,1u);
#endif
#else
        dispatches.gate=uint[3](INTERMEDIATE/32u,count,(JOB_ROWS+3u)/4u);
        dispatches.down=uint[3](HIDDEN/64u,count,(JOB_ROWS+3u)/4u);
#endif
    }
}
