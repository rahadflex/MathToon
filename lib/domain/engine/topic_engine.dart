class TopicGroup {
  const TopicGroup(this.name, this.items, {this.subject = 'Mathematics'});
  final String name;
  final List<String> items;
  final String subject;
}

class TopicEngine {
  static const subjects = <String>['Mathematics', 'Physics', 'Chemistry'];

  static const groups = <TopicGroup>[
    TopicGroup('Addition', ['1+1=2','1+2=3','2+2=4','2+3=5','3+3=6','4+4=8','5+5=10','6+3=9','7+2=9','8+2=10','10+10=20','15+5=20','20+30=50','25+25=50','100+100=200']),
    TopicGroup('Subtraction', ['2-1=1','5-2=3','10-5=5','10-1=9','20-10=10']),
    TopicGroup('Multiplication', ['2x2=4','3x3=9','4x4=16','5x5=25','6x6=36']),
    TopicGroup('Division', ['4/2=2','9/3=3','10/2=5','12/4=3']),
    TopicGroup('Algebra', ['x+2=5','2x=10','a²+b²=c²','E=mc²']),
    TopicGroup('Geometry', ['Pythagoras theorem','Triangle area','Circle area']),
    TopicGroup('Advanced Mathematics', ['Calculus','Trigonometry','Probability']),

    TopicGroup('Motion and Kinematics', ['Speed = distance / time','v = u + at','s = ut + 1/2 at²','v² = u² + 2as','Uniform acceleration'], subject: 'Physics'),
    TopicGroup('Newton Laws and Forces', ['F = ma','Newton\'s First Law','Newton\'s Third Law','Weight = mg','Friction'], subject: 'Physics'),
    TopicGroup('Work, Energy and Power', ['W = F × d','Kinetic energy = 1/2 mv²','Potential energy = mgh','Power = work / time','Conservation of energy'], subject: 'Physics'),
    TopicGroup('Gravity and Momentum', ['Universal gravitation','Momentum = mv','Impulse = force × time','Free fall','Escape velocity'], subject: 'Physics'),
    TopicGroup('Waves, Light and Electricity', ['Wave speed = frequency × wavelength','Reflection of light','Refraction of light','Ohm\'s law V = IR','Electric power = VI'], subject: 'Physics'),

    TopicGroup('Atoms and Elements', ['Atomic structure','Protons, neutrons and electrons','Atomic number','Isotopes','Periodic table'], subject: 'Chemistry'),
    TopicGroup('Chemical Bonding', ['Ionic bonds','Covalent bonds','Metallic bonds','Valency','Molecular structure'], subject: 'Chemistry'),
    TopicGroup('Chemical Reactions', ['Balancing chemical equations','Synthesis reaction','Decomposition reaction','Displacement reaction','Combustion'], subject: 'Chemistry'),
    TopicGroup('Acids, Bases and Salts', ['pH scale','Neutralization','Strong and weak acids','Indicators','Salt formation'], subject: 'Chemistry'),
    TopicGroup('Moles and Solutions', ['Mole concept','Avogadro constant','Molar mass','Concentration','Dilution'], subject: 'Chemistry'),
  ];

  static List<TopicGroup> groupsFor(String subject) =>
      groups.where((group) => group.subject == subject ||
          (subject == 'Mathematics' && group.subject == 'Mathematics')).toList();
}
