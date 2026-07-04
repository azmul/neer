/** Bengali-numeral helpers — mirrors mobile_app's Bn utility. */

const DIGITS = ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"];

/** Converts every ASCII digit in the input to Bengali numerals. */
export function bn(value: number | string): string {
  return String(value).replace(/[0-9]/g, (d) => DIGITS[Number(d)]);
}

/** Formats a Taka amount with Bengali digits and thousands separators. */
export function taka(amount: number): string {
  return "৳" + bn(amount.toLocaleString("en-US"));
}
