// Sample products. They are added to Firestore one time from the Profile screen.
// Image links are placeholders: you can replace them with real book cover links.
String _img(String name) => 'https://picsum.photos/seed/$name/300/400';

final List<Map<String, dynamic>> sampleProducts = [
  // Novels
  {'title': 'The Alchemist', 'author': 'Paulo Coelho', 'price': 180, 'category': 'Novels', 'image': _img('alchemist'), 'description': 'A shepherd boy travels to Egypt to find his treasure and his dream.'},
  {'title': '1984', 'author': 'George Orwell', 'price': 200, 'category': 'Novels', 'image': _img('nineteen84'), 'description': 'A dark story about a society that is watched all the time.'},
  {'title': 'Animal Farm', 'author': 'George Orwell', 'price': 150, 'category': 'Novels', 'image': _img('animalfarm'), 'description': 'Farm animals take control of the farm, and the story turns political.'},
  {'title': 'The Great Gatsby', 'author': 'F. Scott Fitzgerald', 'price': 170, 'category': 'Novels', 'image': _img('gatsby'), 'description': 'A story about love, money and dreams in the 1920s.'},
  {'title': 'To Kill a Mockingbird', 'author': 'Harper Lee', 'price': 190, 'category': 'Novels', 'image': _img('mockingbird'), 'description': 'A young girl learns about justice in a small town.'},
  // Study Books
  {'title': 'Clean Code', 'author': 'Robert C. Martin', 'price': 450, 'category': 'Study Books', 'image': _img('cleancode'), 'description': 'How to write code that is simple and easy to read.'},
  {'title': 'Introduction to Algorithms', 'author': 'Thomas H. Cormen', 'price': 700, 'category': 'Study Books', 'image': _img('algorithms'), 'description': 'A big reference book about algorithms and data structures.'},
  {'title': 'Python Crash Course', 'author': 'Eric Matthes', 'price': 380, 'category': 'Study Books', 'image': _img('python'), 'description': 'A hands-on book for learning Python with projects.'},
  {'title': 'Head First Java', 'author': 'Kathy Sierra', 'price': 420, 'category': 'Study Books', 'image': _img('java'), 'description': 'An easy and visual way to learn Java.'},
  {'title': 'Computer Networking', 'author': 'James Kurose', 'price': 600, 'category': 'Study Books', 'image': _img('networking'), 'description': 'Explains how the internet and computer networks work.'},
  // Notebooks
  {'title': 'A4 Spiral Notebook', 'author': 'Office Plus', 'price': 60, 'category': 'Notebooks', 'image': _img('spiral'), 'description': '100 sheets, lined paper, strong spiral cover.'},
  {'title': 'Pocket Notebook', 'author': 'Office Plus', 'price': 30, 'category': 'Notebooks', 'image': _img('pocket'), 'description': 'Small notebook that fits in your pocket.'},
  {'title': 'Hardcover Journal', 'author': 'Office Plus', 'price': 120, 'category': 'Notebooks', 'image': _img('journal'), 'description': 'Hard cover journal with a bookmark ribbon.'},
  {'title': 'Graph Paper Notebook', 'author': 'Office Plus', 'price': 75, 'category': 'Notebooks', 'image': _img('graph'), 'description': 'Square grid paper for math and engineering.'},
  {'title': 'Sticky Notes Pack', 'author': 'Office Plus', 'price': 40, 'category': 'Notebooks', 'image': _img('sticky'), 'description': 'Colorful sticky notes, 5 pads in one pack.'},
  // Pens
  {'title': 'Blue Ballpoint Pens (10)', 'author': 'Pen House', 'price': 50, 'category': 'Pens', 'image': _img('ballpoint'), 'description': 'Smooth blue ballpoint pens, pack of 10.'},
  {'title': 'Gel Pen Set', 'author': 'Pen House', 'price': 90, 'category': 'Pens', 'image': _img('gelpen'), 'description': 'Gel pens in 12 colors.'},
  {'title': 'Fountain Pen', 'author': 'Pen House', 'price': 250, 'category': 'Pens', 'image': _img('fountain'), 'description': 'A classic fountain pen with ink cartridges.'},
  {'title': 'Highlighter Set', 'author': 'Pen House', 'price': 70, 'category': 'Pens', 'image': _img('highlighter'), 'description': '6 bright highlighters for studying.'},
  {'title': 'Permanent Markers (4)', 'author': 'Pen House', 'price': 65, 'category': 'Pens', 'image': _img('markers'), 'description': 'Black and colored permanent markers.'},
];
