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

#if CASE == 1
// Both `$for` statements expanded from this macro are reported, although they share a location.
#define UNROLL4(v) $for(v in Range(0, 4))
//WARN:            ^ compile-time '$for' is deprecated
//WARN:            ^ compile-time '$for' is deprecated and will be removed in Slang 202c.
//WARN:            ^ compile-time '$for' is deprecated
//WARN:            ^ compile-time '$for' is deprecated and will be removed in Slang 202c.
#endif

RWStructuredBuffer<int> outputBuffer;

[numthreads(1, 1, 1)]
void main(uint3 dispatchThreadID : SV_DispatchThreadID)
{
    int sum = 0;

    // The suggested replacement for `$for` is accepted in every language version.
    [ForceUnroll]
    for (int j = 0; j < 4; j++)
    {
        sum += j;
    }

#if CASE == 1
    $for(i in Range(0, 4))
/*WARN:
    ^ compile-time '$for' is deprecated
    ^ compile-time '$for' is deprecated and will be removed in Slang 202c. Use a 'for' loop with the '[ForceUnroll]' attribute instead.
*/
    {
        sum += i;
    }
    UNROLL4(k) { sum += k; }
    UNROLL4(k) { sum += k; }
#elif CASE == 2
    // A removed `$for` is still parsed, so errors in its body are reported.
    $for(i in Range(0, 4))
/*ERR:
    ^ compile-time '$for' has been removed
    ^ compile-time '$for' has been removed in Slang 202c. Use a 'for' loop with the '[ForceUnroll]' attribute instead.
*/
    {
        sum += undefinedValue;
//ERR:         ^^^^^^^^^^^^^^ undefined identifier
//ERR:         ^^^^^^^^^^^^^^ undefined identifier 'undefinedValue'.
    }
#else
    $for(i in Range(0, 4))
    {
        sum += i;
    }
#endif
    outputBuffer[0] = sum;
}
