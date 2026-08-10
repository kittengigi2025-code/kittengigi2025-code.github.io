class TextSet {
  final String id;
  final String title;
  final List<String> textAssetPaths;
  final List<String> audioAssetPaths;

  const TextSet({
    required this.id,
    required this.title,
    required this.textAssetPaths,
    required this.audioAssetPaths,
  });
}

const qianziwenTextSet = TextSet(
  id: 'qianziwen',
  title: '千字文学习',
  textAssetPaths: [
    'assets/text/千字文一.md',
    'assets/text/千字文二.md',
    'assets/text/千字文三.md',
    'assets/text/千字文四.md',
    'assets/text/千字文五.md',
  ],
  audioAssetPaths: [
    'assets/audio/千字文1.mp3',
    'assets/audio/千字文2.mp3',
    'assets/audio/千字文3.mp3',
    'assets/audio/千字文4.mp3',
    'assets/audio/千字文5.mp3',
  ],
);

// 增广贤文的文本/音频文件还没有提供，先按千字文同样的命名规则占位。
// 实际文件到位后，把下面两个列表改成跟文件数量、文件名一致即可。
const zengguangXianwenTextSet = TextSet(
  id: 'zengguangxianwen',
  title: '增广贤文学习',
  textAssetPaths: [
    'assets/text/增广贤文一.md',
    'assets/text/增广贤文二.md',
    'assets/text/增广贤文三.md',
    'assets/text/增广贤文四.md',
    'assets/text/增广贤文五.md',
  ],
  audioAssetPaths: [
    'assets/audio/增广贤文1.mp3',
    'assets/audio/增广贤文2.mp3',
    'assets/audio/增广贤文3.mp3',
    'assets/audio/增广贤文4.mp3',
    'assets/audio/增广贤文5.mp3',
  ],
);

const allTextSets = [qianziwenTextSet, zengguangXianwenTextSet];
