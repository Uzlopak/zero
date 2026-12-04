void boundary_publish_logit(uint expert,float value) {
    if (gl_SubgroupInvocationID==0u && expert<EXPERTS) {
        logits[expert]=value;
        float v=moe_sigmoid(value);
        route_probability[expert]=v;
        route_score[expert]=v+p[8u+WIDTH+WIDTH*TAPS+expert];
    }
}
void router_stage() {
    uint lane=gl_SubgroupInvocationID;
    const uint quads=WIDTH/4u, subgroups=64u;
    [[dont_unroll]] for (uint expert=2u*gl_SubgroupID;expert<EXPERTS;expert+=2u*subgroups) {
        float first=0.0, second=0.0;
        [[dont_unroll]] for (uint q=lane;q<quads;q+=16u) {
            vec4 value=vec4(scratch[4u*q],scratch[4u*q+1u],scratch[4u*q+2u],scratch[4u*q+3u]);
            first+=dot(value,router[expert*quads+q]);
            if (expert+1u<EXPERTS) second+=dot(value,router[(expert+1u)*quads+q]);
        }
        first=subgroupAdd(first); second=subgroupAdd(second);
        boundary_publish_logit(expert,first); boundary_publish_logit(expert+1u,second);
    }
    barrier();
    if (gl_SubgroupID!=0u) return;
    const uint none=0xffffffffu;
    const float lowest=uintBitsToFloat(0xff800000u);
    uint used=0u, top=uint(routes.length());
    float sum=0.0;
    [[dont_unroll]] for (uint slot=0u;slot<top;++slot) {
        float best=lowest; uint candidate=none;
        [[dont_unroll]] for (uint e=lane;e<EXPERTS;e+=16u) {
            if ((used&(1u<<(e/16u)))!=0u) continue;
            float value=isnan(route_score[e])?lowest:route_score[e];
            if (candidate==none || value>best) { best=value; candidate=e; }
        }
        float peak=subgroupMax(best);
        uint expert=subgroupMin(best==peak?candidate:none);
        if (expert%16u==lane) used|=1u<<(expert/16u);
        if (lane==0u) { route_selected[slot]=expert; sum+=route_probability[expert]; }
    }
    if (lane==0u) {
        float den=moe_route_denominator(sum);
        bool invalid=false;
        for (uint slot=0u;slot<top;++slot) {
            uint expert=route_selected[slot];
            float weight=(route_probability[expert]/den)*p[6];
            invalid=invalid || isnan(weight) || isinf(weight);
            routes[slot]=MoeRoute(expert,weight);
        }
        if (CHECK_ROUTE && invalid) atomicOr(route_error,1u);
    }
}
