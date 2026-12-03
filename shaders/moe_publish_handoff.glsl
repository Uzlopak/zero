bool publish_handoff() {
    const uint ready = 0x40000000u, abort_bit = 0x80000000u;
    const int storage = gl_StorageSemanticsBuffer;
    const int release = gl_SemanticsRelease | gl_SemanticsMakeAvailable;
    const int acquire = gl_SemanticsAcquire | gl_SemanticsMakeVisible;
    // Publish all workgroup lanes' FP16 SwiGLU handoff SSBO writes before incrementing
    // the device-scope arrival chain. The final acquire is propagated to
    // all consumer lanes. Timeout wins via CAS or observes the ready state.
    memoryBarrier(gl_ScopeDevice, storage, release);
    controlBarrier(gl_ScopeWorkgroup, gl_ScopeWorkgroup, gl_StorageSemanticsBuffer,
                   gl_SemanticsAcquireRelease);
    if (gl_LocalInvocationIndex == 0u) {
        uint count = gl_NumWorkGroups.x;
        uint seen = atomicAdd(state[1], 1u, gl_ScopeDevice, storage,
                              gl_SemanticsAcquireRelease |
                              gl_SemanticsMakeAvailable | gl_SemanticsMakeVisible) + 1u;
        if (seen == count)
            atomicCompSwap(state[1], count, ready | count, gl_ScopeDevice, storage,
                           release, 0, gl_SemanticsRelaxed);
        for (uint spin = 0u; spin < 1048576u; ++spin) {
            seen = atomicLoad(state[1], gl_ScopeDevice, storage, acquire);
            if ((seen & (ready | abort_bit)) != 0u) break;
        }
        for (uint attempt = 0u; attempt <= count && (seen & (ready | abort_bit)) == 0u; ++attempt) {
            uint old = atomicCompSwap(state[1], seen, seen | abort_bit, gl_ScopeDevice, 0,
                                      gl_SemanticsRelaxed, 0, gl_SemanticsRelaxed);
            seen = old == seen ? seen | abort_bit : old;
        }
        grid_ready = uint((seen & ready) != 0u);
    }
    barrier();
    // Each consumer lane acquires the same terminal publication.
    if (grid_ready == 0u) return false;
    return (atomicLoad(state[1], gl_ScopeDevice, storage, acquire) & ready) != 0u;
}
