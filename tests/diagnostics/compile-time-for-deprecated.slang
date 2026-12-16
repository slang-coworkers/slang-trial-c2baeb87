// compile-time-for-deprecated.slang

// Tests diagnostics for the compile-time `$for` statement: it is accepted silently
// before Slang 2025, deprecated in Slang 2025 and 2026, and removed in Slang 202c.

//TEST:SIMPLE(filecheck=CHECK):-std 2018 -stage compute -entry main -target hlsl -DCASE=0
//DIAGNOSTIC_TEST:SIMPLE(diag=WARN):-std 2025 -stage compute -entry main -target hlsl -DCASE=1
//DIAGNOSTIC_TEST:SIMPLE(diag=WARN):-std 2026 -stage compute -entry main -target hlsl -DCASE=1
//DIAGNOSTIC_TEST:SIMPLE(diag=ERR):-std 202c -stage compute -entry main -target hlsl -DCASE=2

// No diagnostics expected before Slang 2025
//CHECK: result code = 0
//CHECK-NEXT: standard error = {
//CHECK-NEXT: }

RWStructuredBuffer<int> outputBuffer;

[numthreads(1, 1, 1)]
void main(uint3 dispatchThreadID : SV_DispatchThreadID)
{
    int sum = 0;
#if CASE == 1
    $for(i in Range(0, 4))
/*WARN:
    ^ compile-time '$for' is deprecated and will be removed in Slang 202c. Use a 'for' loop with the '[ForceUnroll]' attribute instead.
*/
#elif CASE == 2
    $for(i in Range(0, 4))
/*ERR:
    ^ compile-time '$for' has been removed in Slang 202c. Use a 'for' loop with the '[ForceUnroll]' attribute instead.
*/
#else
    $for(i in Range(0, 4))
#endif
    {
        sum += i;
    }
    outputBuffer[0] = sum;
}
