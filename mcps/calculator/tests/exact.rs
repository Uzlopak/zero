use num_bigint::BigInt;
use zero_calculator::calculate;

#[test]
fn arithmetic_and_precedence_are_exact() {
    for (expression, result, fraction) in [
        ("0.1+0.2", "0.3", "3/10"),
        ("1/3+1/7", "10/21", "10/21"),
        ("2^3^2", "512", "512"),
        ("-2^2", "-4", "-4"),
        ("(-2)^2", "4", "4"),
        ("2^-2", "0.25", "1/4"),
        ("1e-2 + .5", "0.51", "51/100"),
        ("19//4*3", "12", "12"),
        ("-7//3", "-2", "-2"),
        ("50%", "0.5", "1/2"),
        ("10^900+1-10^900", "1", "1"),
    ] {
        let answer = calculate(expression).unwrap_or_else(|e| panic!("{expression}: {e}"));
        assert_eq!(
            (answer.result.as_str(), answer.fraction.as_str()),
            (result, fraction),
            "{expression}"
        );
    }
}

#[test]
fn rejects_invalid_and_unbounded_input() {
    for expression in [
        "1/0",
        "2//0",
        "2(3)",
        "1e",
        "2^1000000000",
        "0^0",
        "1;2",
        "sqrt(2)",
        "",
    ] {
        assert!(calculate(expression).is_err(), "accepted {expression}");
    }
    assert!(calculate(&"1".repeat(2049)).is_err());
    assert!(calculate(&format!("{}1{}", "(".repeat(33), ")".repeat(33))).is_err());
}

#[test]
fn exact_functions_and_rational_powers() {
    for (input, fraction) in [
        ("sqrt(3^2+4^2)", "5"),
        ("sqrt(4/9)", "2/3"),
        ("root(-8,3)", "-2"),
        ("(8/27)^(-2/3)", "9/4"),
        ("round(-1.235,2)", "-31/25"),
        ("round(2.5)", "3"),
        ("floor(-3/2)", "-2"),
        ("ceil(-3/2)", "-1"),
        ("mod(-7/3,1/2)", "-1/3"),
        ("gcd(-48,18)", "6"),
        ("lcm(21,6)", "42"),
        ("lcm(0,0)", "0"),
        ("factorial(100)/factorial(99)", "100"),
        ("choose(100,50)", "100891344545564193334812497256"),
        ("idiv(-7,3)", "-2"),
        ("bitNot(-2)", "1"),
        ("bitAnd(13,7)", "5"),
        ("bitOr(8,3)", "11"),
        ("bitXor(12,10)", "6"),
        ("shr(-9,2)", "-3"),
        ("shl(1,128)", "340282366920938463463374607431768211456"),
        ("median(3,10,2,1)", "5/2"),
        ("mean(1,2,4)", "7/3"),
        ("variance(1,2,3)", "2/3"),
        ("sampleVariance(1,2,3)", "1"),
        ("stdev(2,4,4,4,5,5,7,9)", "2"),
        ("sampleStdev(2,4,6)", "2"),
        ("variance(10^300+1,10^300+2)", "1/4"),
    ] {
        assert_eq!(
            calculate(input)
                .unwrap_or_else(|e| panic!("{input}: {e}"))
                .fraction,
            fraction,
            "{input}"
        );
    }
    for input in [
        "root(8,0)",
        "root(-8,2)",
        "root(9,3)",
        "(2/3)^(1/2)",
        "factorial(-1)",
        "factorial(0.5)",
        "choose(4,5)",
        "gcd(2,1.1)",
        "sqrt()",
        "sqrt(1,2)",
        "mean()",
        "max(1,)",
        "sampleVariance(1)",
        "shr(1,-1)",
        "shl(0,10^500)",
        "round(1,51)",
        "mod(1,0)",
    ] {
        assert!(calculate(input).is_err(), "accepted {input}");
    }
}

#[test]
fn rational_operations_obey_cross_multiplication() {
    let mut seed = 127u64;
    let mut next = || {
        seed = seed.wrapping_mul(1664525).wrapping_add(1013904223) & 0xffff_ffff;
        seed as i64 + 1
    };
    for _ in 0..200 {
        let a = next() - next();
        let b = next();
        let c = next() - next();
        let d = next();
        for (op, p, q) in [
            (
                "+",
                a as i128 * d as i128 + c as i128 * b as i128,
                b as i128 * d as i128,
            ),
            (
                "-",
                a as i128 * d as i128 - c as i128 * b as i128,
                b as i128 * d as i128,
            ),
            ("*", a as i128 * c as i128, b as i128 * d as i128),
        ] {
            let expression = format!("({a}/{b}){op}({c}/{d})");
            let answer = calculate(&expression).unwrap();
            let (n, den) = answer
                .fraction
                .split_once('/')
                .unwrap_or((&answer.fraction, "1"));
            let n: BigInt = n.parse().unwrap();
            let den: BigInt = den.parse().unwrap();
            assert!(den > BigInt::from(0));
            assert_eq!(n * BigInt::from(q), BigInt::from(p) * den, "{expression}");
        }
    }
}
