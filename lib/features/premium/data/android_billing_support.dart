// JNI is supplied by the project's Android dependencies.
// ignore: depend_on_referenced_packages
import 'package:jni/jni.dart';
// The already registered JNI Flutter plugin supplies the application context.
// ignore: depend_on_referenced_packages
import 'package:jni_flutter/jni_flutter.dart';

/// Uses Android's Java security provider to verify the original Play payload.
/// The public key is the Play Console licensing key in X.509 DER format.
bool verifyPlayPurchaseSignature(
  List<int> publicKey,
  List<int> payload,
  List<int> signature,
) {
  return using((arena) {
    final keySpecClass = JClass.forName('java/security/spec/X509EncodedKeySpec')
      ..releasedBy(arena);
    final keyFactoryClass = JClass.forName('java/security/KeyFactory')
      ..releasedBy(arena);
    final signatureClass = JClass.forName('java/security/Signature')
      ..releasedBy(arena);
    final keyBytes = JByteArray.of(publicKey)..releasedBy(arena);
    final payloadBytes = JByteArray.of(payload)..releasedBy(arena);
    final signatureBytes = JByteArray.of(signature)..releasedBy(arena);
    final rsa = 'RSA'.toJString()..releasedBy(arena);
    final algorithm = 'SHA1withRSA'.toJString()..releasedBy(arena);

    final keySpec = keySpecClass.constructorId('([B)V').call<JObject>(
      keySpecClass,
      [keyBytes],
    )..releasedBy(arena);
    final keyFactory =
        keyFactoryClass
            .staticMethodId(
              'getInstance',
              '(Ljava/lang/String;)Ljava/security/KeyFactory;',
            )
            .call(keyFactoryClass, JObject.type, [rsa])
          ..releasedBy(arena);
    final key =
        keyFactoryClass
            .instanceMethodId(
              'generatePublic',
              '(Ljava/security/spec/KeySpec;)Ljava/security/PublicKey;',
            )
            .call(keyFactory, JObject.type, [keySpec])
          ..releasedBy(arena);
    final verifier =
        signatureClass
            .staticMethodId(
              'getInstance',
              '(Ljava/lang/String;)Ljava/security/Signature;',
            )
            .call(signatureClass, JObject.type, [algorithm])
          ..releasedBy(arena);

    signatureClass
        .instanceMethodId('initVerify', '(Ljava/security/PublicKey;)V')
        .call(verifier, jvoid.type, [key]);
    signatureClass.instanceMethodId('update', '([B)V').call(
      verifier,
      jvoid.type,
      [payloadBytes],
    );
    return signatureClass.instanceMethodId('verify', '([B)Z').call(
      verifier,
      jboolean.type,
      [signatureBytes],
    );
  });
}

/// Null when the platform cannot supply a boot count.
int? readAndroidBootCount() {
  try {
    return using((arena) {
      final context = androidApplicationContext..releasedBy(arena);
      final contextClass = JClass.forName('android/content/Context')
        ..releasedBy(arena);
      final settings = JClass.forName(r'android/provider/Settings$Global')
        ..releasedBy(arena);
      final name = 'boot_count'.toJString()..releasedBy(arena);
      final resolver =
          contextClass
              .instanceMethodId(
                'getContentResolver',
                '()Landroid/content/ContentResolver;',
              )
              .call(context, JObject.type, [])
            ..releasedBy(arena);
      final count = settings
          .staticMethodId(
            'getInt',
            '(Landroid/content/ContentResolver;Ljava/lang/String;I)I',
          )
          .call(settings, jint.type, [resolver, name, -1]);
      return count < 0 ? null : count;
    });
  } on Object {
    return null;
  }
}

/// Monotonic device time, including sleep and across application restarts.
int? readAndroidElapsedRealtimeMillis() {
  try {
    return using((arena) {
      final clock = JClass.forName('android/os/SystemClock')..releasedBy(arena);
      return clock
          .staticMethodId('elapsedRealtime', '()J')
          .call(clock, jlong.type, []);
    });
  } on Object {
    return null;
  }
}
