import '../models.dart';

class TopicInfo {
  const TopicInfo({
    required this.definition,
    required this.formulas,
    required this.example,
    required this.mistake,
  });

  final String definition;
  final List<String> formulas;
  final String example;
  final String mistake;
}

const Map<Subject, Map<String, TopicInfo>> topicLibrary = {
  Subject.mathematics: {
    'Quadratic Formula': TopicInfo(
      definition:
          'A quadratic equation has a squared term. The quadratic formula solves it for x every time.',
      formulas: [
        'ax^2 + bx + c = 0',
        'x = (-b +- sqrt(b^2 - 4ac)) / 2a',
        'D = b^2 - 4ac',
      ],
      example: 'x^2 - 5x + 6 = 0 gives D = 1, so x = 2 or x = 3.',
      mistake: 'Forgetting the minus sign in front of b.',
    ),
    'Pythagorean Theorem': TopicInfo(
      definition:
          'In a right triangle, the square of the longest side equals the sum of the squares of the other two.',
      formulas: ['a^2 + b^2 = c^2', 'c = sqrt(a^2 + b^2)'],
      example: 'Sides 3 and 4 give c = sqrt(9 + 16) = 5.',
      mistake: 'Using the theorem on a triangle with no right angle.',
    ),
    'Derivatives': TopicInfo(
      definition:
          'A derivative measures how fast a function changes at a point.',
      formulas: [
        'f(x) = x^n  ->  f\'(x) = n x^(n-1)',
        'f\'(x) = lim (f(x+h) - f(x)) / h',
        '(uv)\' = u\'v + uv\'',
      ],
      example: 'The derivative of x^3 is 3x^2.',
      mistake: 'Forgetting to lower the power by one.',
    ),
    'Trigonometry Basics': TopicInfo(
      definition:
          'Trigonometry links the angles of a right triangle to the ratios of its sides.',
      formulas: [
        'sin(t) = opposite / hypotenuse',
        'cos(t) = adjacent / hypotenuse',
        'sin^2(t) + cos^2(t) = 1',
      ],
      example: 'For a 3-4-5 triangle, sin(t) = 3/5 and cos(t) = 4/5.',
      mistake: 'Mixing up which side is opposite and which is adjacent.',
    ),
    'Probability Basics': TopicInfo(
      definition:
          'Probability measures how likely an event is, from 0 (impossible) to 1 (certain).',
      formulas: [
        'P(A) = favourable / total',
        'P(A or B) = P(A) + P(B) - P(A and B)',
        'P(A and B) = P(A) x P(B)',
      ],
      example: 'Rolling a 6 on one die: P = 1/6.',
      mistake: 'Multiplying probabilities of events that are not independent.',
    ),
    'Linear Equations': TopicInfo(
      definition:
          'A linear equation graphs as a straight line. Solve it by doing the same thing to both sides.',
      formulas: ['y = mx + c', 'm = (y2 - y1) / (x2 - x1)'],
      example: '2x + 3 = 11 gives 2x = 8, so x = 4.',
      mistake: 'Changing only one side of the equation.',
    ),
  },
  Subject.physics: {
    'Equations of Motion': TopicInfo(
      definition:
          'For constant acceleration, three equations link velocity, distance and time.',
      formulas: ['v = u + at', 's = ut + 1/2 at^2', 'v^2 = u^2 + 2as'],
      example: 'From rest with a = 2 m/s^2 for 5 s: v = 10 m/s.',
      mistake: 'Using these equations when acceleration is not constant.',
    ),
    'Newton Second Law': TopicInfo(
      definition:
          'The net force on an object equals its mass times its acceleration.',
      formulas: ['F = ma', 'a = F / m', 'W = mg'],
      example: 'A 2 kg mass pushed with 10 N accelerates at 5 m/s^2.',
      mistake: 'Using one force instead of the net force.',
    ),
    'Work Energy Power': TopicInfo(
      definition:
          'Work is energy transferred by a force. Power is how fast work is done.',
      formulas: ['W = F d cos(t)', 'KE = 1/2 m v^2', 'P = W / t'],
      example: 'Lifting 10 N through 3 m does 30 J of work.',
      mistake: 'Ignoring the angle between force and movement.',
    ),
    'Momentum': TopicInfo(
      definition:
          'Momentum is mass times velocity. In a closed system it is conserved.',
      formulas: ['p = mv', 'm1 u1 + m2 u2 = m1 v1 + m2 v2', 'J = F t = change in p'],
      example: 'A 2 kg ball at 3 m/s has p = 6 kg m/s.',
      mistake: 'Forgetting that velocity has a direction and sign.',
    ),
    'Ohm Law': TopicInfo(
      definition:
          'The current through a conductor is proportional to the voltage across it.',
      formulas: ['V = IR', 'P = VI', 'R = R1 + R2'],
      example: '12 V across 4 ohms gives I = 3 A.',
      mistake: 'Adding resistors in parallel as if they were in series.',
    ),
  },
  Subject.chemistry: {
    'Balancing Equations': TopicInfo(
      definition:
          'A balanced equation has the same number of each atom on both sides.',
      formulas: ['2H2 + O2 -> 2H2O', 'N2 + 3H2 -> 2NH3'],
      example: 'Hydrogen burning: 2H2 + O2 -> 2H2O has 4 H and 2 O on each side.',
      mistake: 'Changing subscripts instead of coefficients.',
    ),
    'Moles': TopicInfo(
      definition:
          'The mole counts particles. One mole contains 6.02 x 10^23 of them.',
      formulas: ['n = m / M', 'N = n x NA', 'NA = 6.02 x 10^23'],
      example: '18 g of water (M = 18) is 1 mole.',
      mistake: 'Mixing grams and moles in the same step.',
    ),
    'Acids and Bases': TopicInfo(
      definition:
          'The pH scale shows how acidic or basic a solution is. Seven is neutral.',
      formulas: ['pH = -log[H+]', 'pH + pOH = 14', 'Acid + Base -> Salt + Water'],
      example: '[H+] = 0.001 M gives pH = 3.',
      mistake: 'Forgetting that pH is logarithmic.',
    ),
    'Ideal Gas Law': TopicInfo(
      definition:
          'The ideal gas law links pressure, volume, amount and temperature of a gas.',
      formulas: ['PV = nRT', 'R = 8.314 J/(mol K)', 'P1V1 / T1 = P2V2 / T2'],
      example: '1 mol at 273 K and 101 kPa takes up about 22.4 L.',
      mistake: 'Using Celsius instead of Kelvin.',
    ),
    'Atomic Structure': TopicInfo(
      definition:
          'Atoms have protons and neutrons in the nucleus and electrons around it.',
      formulas: ['Z = number of protons', 'A = protons + neutrons', 'Electrons = Z (neutral atom)'],
      example: 'Carbon-12 has 6 protons, 6 neutrons and 6 electrons.',
      mistake: 'Confusing atomic number with mass number.',
    ),
  },
};

const Map<Subject, TopicInfo> genericInfo = {
  Subject.mathematics: TopicInfo(
    definition: 'Mathematics describes patterns with numbers and symbols.',
    formulas: ['y = f(x)', 'a + b = b + a', 'a x (b + c) = ab + ac'],
    example: 'Try small numbers first to see the pattern.',
    mistake: 'Skipping steps and losing a sign.',
  ),
  Subject.physics: TopicInfo(
    definition: 'Physics explains how matter, energy and forces behave.',
    formulas: ['F = ma', 'E = mc^2', 'v = d / t'],
    example: 'A car travelling 60 km in 2 hours averages 30 km/h.',
    mistake: 'Forgetting units.',
  ),
  Subject.chemistry: TopicInfo(
    definition: 'Chemistry studies matter and how it changes in reactions.',
    formulas: ['Reactants -> Products', 'n = m / M', 'PV = nRT'],
    example: 'Mass is conserved: atoms are rearranged, not created.',
    mistake: 'Not balancing the equation.',
  ),
};

TopicInfo? findTopic(Subject subject, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return null;
  final entries = topicLibrary[subject]!.entries;
  for (final e in entries) {
    if (e.key.toLowerCase() == q) return e.value;
  }
  for (final e in entries) {
    final k = e.key.toLowerCase();
    if (k.contains(q) || q.contains(k)) return e.value;
  }
  return null;
}
