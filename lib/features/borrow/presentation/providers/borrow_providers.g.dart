// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'borrow_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Borrow repository provider

@ProviderFor(borrowRepository)
final borrowRepositoryProvider = BorrowRepositoryProvider._();

/// Borrow repository provider

final class BorrowRepositoryProvider
    extends
        $FunctionalProvider<
          BorrowRepository,
          BorrowRepository,
          BorrowRepository
        >
    with $Provider<BorrowRepository> {
  /// Borrow repository provider
  BorrowRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'borrowRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$borrowRepositoryHash();

  @$internal
  @override
  $ProviderElement<BorrowRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BorrowRepository create(Ref ref) {
    return borrowRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BorrowRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BorrowRepository>(value),
    );
  }
}

String _$borrowRepositoryHash() => r'da0e41ac981300f95718508904d047e8a5233ccb';

/// Borrow limits state

@ProviderFor(BorrowLimits)
final borrowLimitsProvider = BorrowLimitsProvider._();

/// Borrow limits state
final class BorrowLimitsProvider
    extends $AsyncNotifierProvider<BorrowLimits, BorrowLimit> {
  /// Borrow limits state
  BorrowLimitsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'borrowLimitsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$borrowLimitsHash();

  @$internal
  @override
  BorrowLimits create() => BorrowLimits();
}

String _$borrowLimitsHash() => r'e35d150d828d85717cca6f6f5e6f8c19878c4684';

/// Borrow limits state

abstract class _$BorrowLimits extends $AsyncNotifier<BorrowLimit> {
  FutureOr<BorrowLimit> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<BorrowLimit>, BorrowLimit>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<BorrowLimit>, BorrowLimit>,
              AsyncValue<BorrowLimit>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Active borrows state

@ProviderFor(ActiveBorrows)
final activeBorrowsProvider = ActiveBorrowsProvider._();

/// Active borrows state
final class ActiveBorrowsProvider
    extends $AsyncNotifierProvider<ActiveBorrows, List<Borrow>> {
  /// Active borrows state
  ActiveBorrowsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeBorrowsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeBorrowsHash();

  @$internal
  @override
  ActiveBorrows create() => ActiveBorrows();
}

String _$activeBorrowsHash() => r'3ff86a754a08fcb053491fa719f6c34e0e2d1001';

/// Active borrows state

abstract class _$ActiveBorrows extends $AsyncNotifier<List<Borrow>> {
  FutureOr<List<Borrow>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Borrow>>, List<Borrow>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Borrow>>, List<Borrow>>,
              AsyncValue<List<Borrow>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Borrow book controller

@ProviderFor(BorrowBookController)
final borrowBookControllerProvider = BorrowBookControllerProvider._();

/// Borrow book controller
final class BorrowBookControllerProvider
    extends $AsyncNotifierProvider<BorrowBookController, Borrow?> {
  /// Borrow book controller
  BorrowBookControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'borrowBookControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$borrowBookControllerHash();

  @$internal
  @override
  BorrowBookController create() => BorrowBookController();
}

String _$borrowBookControllerHash() =>
    r'3b8496cb0b54f9d273914c77f597e9336ac4be75';

/// Borrow book controller

abstract class _$BorrowBookController extends $AsyncNotifier<Borrow?> {
  FutureOr<Borrow?> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Borrow?>, Borrow?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Borrow?>, Borrow?>,
              AsyncValue<Borrow?>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
