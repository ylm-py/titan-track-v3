// Sums of decimal weights carry binary leftovers (4002.0000000005). Every number on a
// chart goes through here: rounded, grouped, and without trailing zeros.
export const formatNumber = (value: number, maxDecimals = 1): string =>
  (Number.isFinite(value) ? value : 0).toLocaleString(undefined, { maximumFractionDigits: maxDecimals });

// "4,002 kg", "69.5 kg"
export const formatKg = (value: number): string => `${formatNumber(value)} kg`;

// "70.20 kg": always two decimals, like the weigh-ins in the iPhone app.
export const formatBodyweight = (value: number): string =>
  `${value.toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 })} kg`;

// Axis ticks: "0", "500", "1.5k"
export const formatCompact = (value: number): string =>
  (Math.abs(value) >= 1000 ? `${formatNumber(value / 1000)}k` : formatNumber(value));
