import {
  ComputeEngine,
  isFunction,
  isExpression,
  isNumber,
  type Expression
} from '@cortex-js/compute-engine';
import type { MathJsonExpression as Expr } from '@cortex-js/compute-engine/math-json';
import { CalculationError } from './errors.ts';
import { evaluateRational } from './calculate.ts';
import { asJson, expression } from './expression.ts';
import type { Request, Answer } from './evaluate.ts';

// Keep guard digits beyond the largest requested display precision. Calls never
// change engine settings or create bindings shared with subsequent requests.
const engine = new ComputeEngine({ precision: 120 });

function unit(text: string): Expr {
  if (text.length > 32 || !/^([a-zA-Zµ°]+)(\^[1-9])?([*/][a-zA-Zµ°]+(\^[1-9])?)*$/.test(text))
    throw new CalculationError('Invalid unit syntax', 'units');
  const parts = text.split(/([*/])/);
  const term = (s: string): Expr => {
    const [unit, power] = s.split('^');
    const name = unit === '°C' ? 'degC' : unit === '°F' ? 'degF' : unit;
    return power ? ['Power', name, Number(power)] : name;
  };
  let u = term(parts[0]);
  for (let i = 1; i < parts.length; i += 2)
    u = [parts[i] === '/' ? 'Divide' : 'Multiply', u, term(parts[i + 1])];
  return u;
}

function convert(input: Request): Answer {
  const value = asJson(evaluateRational(input.expression));
  const quantity: Expr = ['Quantity', value, unit(input.fromUnit!)];
  const output = engine.expr(['UnitConvert', quantity, unit(input.toUnit!)]).evaluate();
  if (!output.isValid || !isFunction(output, 'Quantity') || !output.op1.isFinite)
    throw new CalculationError('Unknown or incompatible units', 'units');
  return { result: output.toString(), exact: isNumber(output.op1) && output.op1.isExact };
}

function numeric(expr: Expression, precision: number): Answer {
  const n = expr.N();
  if (!n.isValid || !isNumber(n) || !n.isFinite || n.im !== 0)
    throw new CalculationError('Expected a finite real result', 'domain');
  const result =
    n.bignumRe?.toPrecision(precision).toString() ??
    n.re
      .toPrecision(precision)
      .replace(/(\.\d*?)0+(?=e|$)/, '$1')
      .replace(/\.(?=e|$)/, '');
  if (!/^-?\d+(\.\d+)?(e[+-]?\d+)?$/i.test(result))
    throw new CalculationError('Expected a finite decimal result', 'domain');
  if (Math.abs(Number(result.split(/e/i)[1] ?? 0)) > 1000)
    throw new CalculationError('Result exceeds the supported exponent range', 'limit');
  return { result, precision, exact: false };
}

function render(value: Expression) {
  if (!value.isValid || (value.isFinite === false && value.isNumber))
    throw new CalculationError('Undefined expression', 'domain');
  return value.toString();
}

function solve(input: Request, variable: string): Answer {
  const parts = input.expression.split('=');
  if (parts.length > 2) throw new CalculationError('Use at most one equals sign');
  const lhs = expression(parts[0], input),
    rhs = parts.length === 2 ? expression(parts[1], input) : 0;
  const equation = engine.expr(['Equal', lhs, rhs]);
  const values: unknown = equation.solve(variable);
  if (!Array.isArray(values) || !values.length || !values.every(isExpression))
    throw new CalculationError('No solutions returned for this equation', 'unsolved');
  const solutions = values.map(render);
  return { result: variable + ' = ' + solutions.join(' or ' + variable + ' = '), solutions };
}

export function compute(input: Request): Answer {
  const { operation, variable = 'x', precision = 30 } = input;
  if (operation === 'convert') return convert(input);
  if (operation === 'solve') return solve(input, variable);
  const tree = expression(input.expression, input);
  let value: Expression;
  switch (operation) {
    case 'approximate':
      return numeric(engine.expr(tree), precision);
    case 'simplify':
      value = engine.expr(tree).simplify();
      break;
    case 'expand':
      value = engine.expr(['Expand', tree]).evaluate();
      break;
    case 'factor':
      value = engine.expr(['Factor', tree]).evaluate();
      break;
    case 'differentiate':
      value = engine.expr(['D', tree, variable]).evaluate();
      break;
    case 'integrate':
      value = engine.expr(['Integrate', tree, variable]).evaluate();
      break;
    default:
      throw new CalculationError('Unknown algebra operation');
  }
  if (['Integrate', 'D', 'Factor', 'Expand'].includes(value.operator))
    throw new CalculationError('Operation did not resolve', 'unsolved');
  return { result: render(value) };
}
