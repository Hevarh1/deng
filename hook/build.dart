import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';

/// Compiles the vendored tinyasr Rust crate into a dynamic library for whatever
/// platform Flutter is building, and bundles it with the app.
void main(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) return;

    final code = input.config.code;
    final crate = input.packageRoot.resolve('third_party/tinyasr/');
    final targetDir = input.outputDirectoryShared.resolve('cargo/');
    final triple = _rustTarget(code);

    final linkArgs = <String>[];
    final environment = <String, String>{};
    switch (code.targetOS) {
      case OS.android:
        final clang = code.cCompiler?.compiler;
        if (clang == null) throw StateError('No Android NDK compiler found.');
        final variable = triple.toUpperCase().replaceAll('-', '_');
        environment['CARGO_TARGET_${variable}_LINKER'] = clang.toFilePath();
        final clangTriple = triple.replaceFirst('armv7-', 'armv7a-');
        linkArgs.addAll([
          '--target=$clangTriple${code.android.targetNdkApi}',
          // Required by Google Play for devices with 16 KB memory pages.
          '-Wl,-z,max-page-size=16384',
        ]);
      case OS.iOS:
        environment['IPHONEOS_DEPLOYMENT_TARGET'] = '${code.iOS.targetVersion}.0';
        // Flutter rewrites the library's install name after the build.
        linkArgs.add('-Wl,-headerpad_max_install_names');
      // Not an app platform: `flutter test` runs the engine on the Mac itself.
      case OS.macOS:
        final version = code.macOS.targetVersion;
        environment['MACOSX_DEPLOYMENT_TARGET'] = version == 10 ? '10.15' : '$version.0';
        linkArgs.add('-Wl,-headerpad_max_install_names');
      default:
        throw UnsupportedError('Unsupported platform: ${code.targetOS}');
    }

    final result = await Process.run(_cargo(), [
      'rustc',
      '--release',
      '--lib',
      '--features=c-api',
      '--crate-type=cdylib',
      '--target=$triple',
      '--manifest-path=${crate.resolve('Cargo.toml').toFilePath()}',
      '--target-dir=${targetDir.toFilePath()}',
      '--',
      // tinyasr's 32-bit ARM kernels are written for NEON, which Rust leaves off.
      if (code.targetArchitecture == Architecture.arm) ...['-C', 'target-feature=+neon'],
      for (final arg in linkArgs) ...['-C', 'link-arg=$arg'],
    ], environment: environment);
    if (result.exitCode != 0) {
      throw ProcessException(
        'cargo',
        ['rustc', '--target=$triple'],
        '${result.stderr}\nIf the target is missing, run: rustup target add $triple',
        result.exitCode,
      );
    }

    // The shared cargo directory is overwritten by later builds; keep a copy.
    final name = code.targetOS.dylibFileName('tinyasr');
    final library = input.outputDirectory.resolve(name);
    await File.fromUri(
      targetDir.resolve('$triple/release/$name'),
    ).copy(library.toFilePath());

    output.assets.code.add(
      CodeAsset(
        package: input.packageName,
        name: 'src/tinyasr_bindings.dart',
        linkMode: DynamicLoadingBundled(),
        file: library,
      ),
    );
    output.dependencies.add(crate.resolve('Cargo.toml'));
    await for (final file in Directory.fromUri(
      crate.resolve('src/'),
    ).list(recursive: true)) {
      if (file is File) output.dependencies.add(file.uri);
    }
  });
}

/// Xcode and Android Studio often start without ~/.cargo/bin on the PATH.
String _cargo() {
  final home = Platform.environment['HOME'];
  final installed = File('$home/.cargo/bin/cargo');
  return home != null && installed.existsSync() ? installed.path : 'cargo';
}

String _rustTarget(CodeConfig code) {
  final arch = code.targetArchitecture;
  final simulator =
      code.targetOS == OS.iOS && code.iOS.targetSdk == IOSSdk.iPhoneSimulator;
  return switch ((code.targetOS, arch)) {
    (OS.iOS, Architecture.arm64) =>
      simulator ? 'aarch64-apple-ios-sim' : 'aarch64-apple-ios',
    (OS.iOS, Architecture.x64) => 'x86_64-apple-ios',
    (OS.macOS, Architecture.arm64) => 'aarch64-apple-darwin',
    (OS.android, Architecture.arm64) => 'aarch64-linux-android',
    (OS.android, Architecture.arm) => 'armv7-linux-androideabi',
    (OS.android, Architecture.x64) => 'x86_64-linux-android',
    _ => throw UnsupportedError('Unsupported target: ${code.targetOS} $arch'),
  };
}
