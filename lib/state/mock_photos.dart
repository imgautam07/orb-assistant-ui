/// Demo photo library shown in the Photos panel. Index = Att.mock.
/// Free stock photos from picsum.photos (Unsplash licence), bundled in assets/photos.
/// The name is what the assistant is told the photo shows.
const mockPhotos = [
  ('p17', 'a gravel path through a green park'),
  ('p63', 'a cup of coffee on a red table'),
  ('p29', 'snowy mountains under a blue sky'),
  ('p13', 'a pebble beach on a calm sea'),
  ('p48', 'a laptop on a café table'),
  ('p82', 'pink cherry blossoms'),
  ('p15', 'a waterfall in a rocky valley'),
  ('p102', 'fresh raspberries on a ledge'),
  ('p76', 'a green bike by a wooden barn'),
  ('p110', 'a sunset over green fields'),
  ('p152', 'purple petunia flowers'),
  ('p164', 'colourful houses along a canal'),
  ('p39', 'a record player'),
  ('p10', 'pine forest above a blue lake'),
  ('p54', 'white clouds over a rocky peak'),
  ('p96', 'a game controller on a desk'),
  ('p146', 'a red kids tricycle on a doorstep'),
  ('p106', 'red blossoms against the sky'),
  ('p11', 'a misty river valley'),
  ('p28', 'a lush green canyon'),
  ('p16', 'a rocky shore at the sea'),
  ('p119', 'a clean white desk with a laptop'),
  ('p18', 'tall grass in a meadow'),
  ('p37', 'a cliff covered in red flowers by the sea'),
  ('p19', 'a mossy tree trunk'),
  ('p139', 'wooden beads on a table'),
];

String mockAsset(int i) => 'assets/photos/${mockPhotos[i % mockPhotos.length].$1}.jpg';
String mockName(int i) => mockPhotos[i % mockPhotos.length].$2;
