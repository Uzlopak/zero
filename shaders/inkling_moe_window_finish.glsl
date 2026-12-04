// Included only by the two Down producers. The specialization contract uses
// the shared IDs/macros in specialization_ids.hpp and vk_pipeline.cpp.
layout(constant_id=SPEC_ID_NUM_EXPERTS) const uint WINDOW_CONFIG=4u|(11u<<INKLING_DOWN_EPILOGUE_SHIFT);
const uint WINDOW_TAPS=WINDOW_CONFIG & INKLING_DOWN_EPILOGUE_MASK;
const uint WINDOW_FRAMES=WINDOW_CONFIG>>INKLING_DOWN_EPILOGUE_SHIFT;
layout(std430,binding=0) readonly buffer WindowStep { uvec4 window_step; };
layout(std430,binding=8) writeonly buffer WindowOutput { float window_output[]; };
layout(std430,binding=12) coherent buffer WindowTickets { uint window_tickets[]; };
layout(std430,binding=13) nonprivate buffer WindowHistory { float window_history[]; };
layout(std430,binding=14) readonly buffer WindowResidual { float window_residual[]; };
layout(std430,binding=15) readonly buffer WindowTaps { float window_taps[]; };
shared uint window_last;

float window_reduced(uint token,uint channel) {
    uint top=uint(routes.length())/BATCH_M;
    precise float sum=0.0;
    for (uint slot=0u;slot<top;++slot) sum+=partials[(token*top+slot)*HIDDEN+channel];
    return sum;
}
void window_finish(uint channel,uint active_rows) {
    float scale=inversesqrt(float(WINDOW_TAPS+1u));
    // One elected WG owns 64 channels across the entire window, one per consumer lane.
    // Read all old history before appending, including on uint cursor wrap.
    for (uint token=0u;token<active_rows;++token) {
        float sum=0.0;
        for (uint tap=0u;tap<WINDOW_TAPS;++tap) {
            uint frame=token+tap;
            float value;
            if (frame<WINDOW_TAPS-1u) {
                uint lag=WINDOW_TAPS-1u-frame;
                value=lag>window_step.x?0.0:window_history[((window_step.x-lag)%WINDOW_FRAMES)*HIDDEN+channel];
            } else value=window_reduced(frame-(WINDOW_TAPS-1u),channel);
            sum=fma(value,window_taps[channel*WINDOW_TAPS+tap],sum);
        }
        precise float conv=(window_reduced(token,channel)+sum)*scale;
        precise float result=conv+window_residual[token*HIDDEN+channel];
        window_output[token*HIDDEN+channel]=result;
    }
    for (uint token=0u;token<active_rows;++token)
        window_history[((window_step.x+token)%WINDOW_FRAMES)*HIDDEN+channel]=window_reduced(token,channel);
}
void window_complete(uint tile,uint completed) {
    const int storage=gl_StorageSemanticsBuffer;
    const int publication=gl_SemanticsAcquireRelease|gl_SemanticsMakeAvailable|gl_SemanticsMakeVisible;
    uint active_rows=min(window_step.y,BATCH_M),target=active_rows*(uint(routes.length())/BATCH_M)*8u;
    // Partials is nonprivate: explicit barriers supply availability/visibility
    // without an implicit coherent operation on each load/store. Every lane releases its
    // stores before the WG barrier and elected lane's device-scope arrival.
    // Positive arrivals form one acq_rel chain; zero-work groups never elect a
    // second consumer. No group polls or waits for another scheduled group.
    controlBarrier(gl_ScopeWorkgroup,gl_ScopeDevice,storage,publication);
    if (gl_LocalInvocationIndex==0u) {
        window_last=0u;
        if (completed>0u) {
            uint before=atomicAdd(window_tickets[tile],completed,gl_ScopeDevice,storage,
                publication);
            window_last=uint(before+completed==target);
        }
    }
    // The device-scope acquire/release barrier carries the elected lane's
    // acquired availability chain to every consumer lane and publishes the
    // shared election word. No per-channel atomic reload is needed.
    controlBarrier(gl_ScopeWorkgroup,gl_ScopeDevice,
        storage|gl_StorageSemanticsShared,publication);
    // Uniform WG abort: only the terminal arrival owns all 64 channels. Each
    // XMX route contributes eight eight-channel units, a repair WG only one.
    if (window_last==0u) return;
    if (gl_LocalInvocationIndex>=64u) return;
    window_finish(tile*64u+gl_LocalInvocationIndex,active_rows);
}
