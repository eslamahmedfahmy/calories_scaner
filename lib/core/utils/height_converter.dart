/// Converts a height a person picks as feet and inches into centimetres.
///
/// Feet and inches stay separate integers on purpose: packing them into one
/// double ("5.10") makes 10 inches indistinguishable from 1 inch, which is how
/// a 5'10" user ended up with a 5'1" height and a calorie target to match.
double feetInchesToCm(int feet, int inches) => (feet * 12 + inches) * 2.54;
