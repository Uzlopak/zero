import { calculate } from './calculate.ts';
import { convertBase } from './base.ts';
import { CalculationError } from './errors.ts';
import { CortexWorker } from './worker.ts';

export interface Request {
  expression: string;
  operation?:
    | 'evaluate'
    | 'approximate'
    | 'convert'
    | 'base'
    | 'simplify'
    | 'factor'
    | 'expand'
    | 'solve'
    | 'differentiate'
    | 'integrate';
  precision?: number;
  angleUnit?: 'degrees' | 'radians';
  variable?: string;
  fromUnit?: string;
  toUnit?: string;
  fromBase?: number;
  toBase?: number;
}
export type Answer = {
  result: string;
  fraction?: string;
  exact?: boolean;
  precision?: number;
  base?: number;
  solutions?: string[];
};
const cortex = new CortexWorker();

export function evaluate(input: Request, signal?: AbortSignal): Answer | Promise<Answer> {
  const {
    expression,
    operation = 'evaluate',
    precision,
    angleUnit,
    variable,
    fromUnit,
    toUnit,
    fromBase,
    toBase
  } = input;
  if (expression.length > 2048) throw new CalculationError('Expression exceeds length limit', 'limit');
  if ((precision !== undefined || angleUnit !== undefined) && operation !== 'approximate')
    throw new CalculationError('Use precision or angleUnit only with approximate');
  if (precision !== undefined && (!Number.isInteger(precision) || precision < 1 || precision > 100))
    throw new CalculationError('Use precision from 1 to 100');
  if (
    variable !== undefined &&
    (!['solve', 'integrate', 'differentiate'].includes(operation) || !/^[a-df-z]$/.test(variable))
  )
    throw new CalculationError(
      'Use a single lowercase variable other than e for solve, differentiate or integrate'
    );
  if (operation !== 'base' && (fromBase !== undefined || toBase !== undefined))
    throw new CalculationError('Use base options only with base conversion');
  if (operation !== 'convert' && (fromUnit !== undefined || toUnit !== undefined))
    throw new CalculationError('Use unit options only with convert');
  switch (operation) {
    case 'evaluate':
      return calculate(expression);
    case 'base':
      if (toBase === undefined) throw new CalculationError('Base conversion requires toBase');
      return convertBase(expression, fromBase, toBase);
    case 'convert':
      if (!fromUnit || !toUnit)
        throw new CalculationError('Conversion requires fromUnit and toUnit', 'units');
      break;
  }
  return cortex.run(input, undefined, signal);
}
