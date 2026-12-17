// 用来快速判断文件的类型
extension Ext on String {
  bool get isAudio {
    return endsWith('.mp3') || endsWith('.flac');
  }

  bool get isVideo {
    return endsWith('.mp4') ||
        endsWith('.mkv') ||
        endsWith('.mov') ||
        endsWith(".avi") ||
        endsWith(".wmv") ||
        endsWith(".rmvb") ||
        endsWith(".mpg") ||
        endsWith(".3gp");
  }

  bool get isApk {
    return endsWith('.apk');
  }

  bool get isImg {
    return endsWith('.gif') ||
        endsWith('.jpg') ||
        endsWith('.jpeg') ||
        endsWith('.png') ||
        endsWith('.webp');
  }

  bool get isDoc {
    return toLowerCase().endsWith('.doc') ||
        endsWith('.docx') ||
        endsWith('.ppt') ||
        endsWith('.pptx') ||
        endsWith('.pdf') ||
        endsWith('.xls') ||
        endsWith('.xlsx');
  }

  bool get isText {
    return toLowerCase().endsWith('.txt') || endsWith('.md');
  }

  bool get isPdf {
    return endsWith('.pdf');
  }

  bool get isZip {
    return endsWith('.zip') || endsWith('.7z') || endsWith('.rar');
  }

  String get getType {
    if (isAudio) {
      return 'Music';
    } else if (isVideo) {
      return 'Videos';
    } else if (isImg) {
      return 'Pictures';
    } else if (isPdf || isDoc) {
      return 'Documents';
    } else if (isZip) {
      return 'Archive';
    } else if (isApk) {
      return 'App packages';
    }
    return 'Unknown';
  }
}
