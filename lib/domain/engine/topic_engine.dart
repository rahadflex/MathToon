class TopicGroup {
  const TopicGroup(this.name, this.items);
  final String name;
  final List<String> items;
}

class TopicEngine {
  static const groups = <TopicGroup>[
    TopicGroup('Addition', ['1+1=2','1+2=3','2+2=4','2+3=5','3+3=6','4+4=8','5+5=10','6+3=9','7+2=9','8+2=10','10+10=20','15+5=20','20+30=50','25+25=50','100+100=200']),
    TopicGroup('Subtraction', ['2-1=1','5-2=3','10-5=5','10-1=9','20-10=10']),
    TopicGroup('Multiplication', ['2x2=4','3x3=9','4x4=16','5x5=25','6x6=36']),
    TopicGroup('Division', ['4/2=2','9/3=3','10/2=5','12/4=3']),
    TopicGroup('Algebra', ['x+2=5','2x=10','a²+b²=c²','E=mc²']),
    TopicGroup('Geometry', ['Pythagoras','Triangle Area','Circle Area']),
    TopicGroup('Advanced', ['Calculus','Trigonometry','Probability']),
  ];
}
