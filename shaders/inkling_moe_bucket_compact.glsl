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
    uint full=total-short_prefix[EXPERTS-1u];
    // Canonical jobs and inverse packed-row indices remain unchanged. Append
    // [M8 count, M8 job IDs..., M4 job IDs...] after the actual canonical jobs.
    // The indirect ABI in specialization_ids.hpp assigns one grid to each list.
    if (lane==0u) compact.jobs[total*MOE_JOB_WORDS]=full;
    for (uint e=lane; e<EXPERTS; e+=gl_WorkGroupSize.x) {
        uint tiles=(expert_count[e]+JOB_ROWS-1u)/JOB_ROWS;
        uint earlier_short=e>0u ? short_prefix[e-1u] : 0u;
        for (uint j=0u; j<tiles; ++j) {
            bool small=expert_count[e]-j*JOB_ROWS<=4u;
            uint index=small ? full+short_prefix[e]-1u : first_job[e]-earlier_short+j;
            compact.jobs[total*MOE_JOB_WORDS+1u+index]=first_job[e]+j;
        }
    }
#endif
    for (uint slot=lane; slot<rows*top; slot+=gl_WorkGroupSize.x) {
        uint e=routes[slot].expert;
        if (e>=EXPERTS) continue;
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
        dispatches.gather=uint[3](count*JOB_ROWS,1u,1u);
        dispatches.short_gate=uint[3](INTERMEDIATE/32u,count-full,1u);
        dispatches.short_down=uint[3](HIDDEN/64u,count-full,1u);
#else
        dispatches.gate=uint[3](INTERMEDIATE/32u,count,(JOB_ROWS+3u)/4u);
        dispatches.down=uint[3](HIDDEN/64u,count,(JOB_ROWS+3u)/4u);
#endif
    }
}
