#ifndef ZERO_XMX_DECODE_NONLINEAR
#define ZERO_XMX_DECODE_NONLINEAR
float xmx_decode_tanh(float x) {
    float a=abs(x);
    // The small-argument polynomial avoids cancellation in 1-exp(-2*a).
    // Its truncation error at 1/16 is below FP32 rounding; the independent
    // probe bounds the complete GPU implementation, including EXP/reciprocal.
    if (a<0.0625) {
        float q=x*x;
        return x*fma(q,fma(q,fma(q,-17.0/315.0,2.0/15.0),-1.0/3.0),1.0);
    }
    float e=exp(-2.0*a);
    float t=(1.0-e)/(1.0+e);
    return uintBitsToFloat(floatBitsToUint(t)|(floatBitsToUint(x)&0x80000000u));
}
#endif
