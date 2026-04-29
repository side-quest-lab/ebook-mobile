// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(notificationsRepository)
final notificationsRepositoryProvider = NotificationsRepositoryProvider._();

final class NotificationsRepositoryProvider
    extends
        $FunctionalProvider<
          NotificationsRepository,
          NotificationsRepository,
          NotificationsRepository
        >
    with $Provider<NotificationsRepository> {
  NotificationsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationsRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationsRepositoryHash();

  @$internal
  @override
  $ProviderElement<NotificationsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NotificationsRepository create(Ref ref) {
    return notificationsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationsRepository>(value),
    );
  }
}

String _$notificationsRepositoryHash() =>
    r'a9f6f8caac2afd57c7b889b18ba96cd4555401b1';

@ProviderFor(NotificationsFilterNotifier)
final notificationsFilterProvider = NotificationsFilterNotifierProvider._();

final class NotificationsFilterNotifierProvider
    extends
        $NotifierProvider<NotificationsFilterNotifier, NotificationsFilter> {
  NotificationsFilterNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationsFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationsFilterNotifierHash();

  @$internal
  @override
  NotificationsFilterNotifier create() => NotificationsFilterNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationsFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationsFilter>(value),
    );
  }
}

String _$notificationsFilterNotifierHash() =>
    r'2020c30aaa41a40fb881839642d1c3181a38f533';

abstract class _$NotificationsFilterNotifier
    extends $Notifier<NotificationsFilter> {
  NotificationsFilter build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<NotificationsFilter, NotificationsFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NotificationsFilter, NotificationsFilter>,
              NotificationsFilter,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

@ProviderFor(NotificationsList)
final notificationsListProvider = NotificationsListProvider._();

final class NotificationsListProvider
    extends $AsyncNotifierProvider<NotificationsList, List<AppNotification>> {
  NotificationsListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationsListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationsListHash();

  @$internal
  @override
  NotificationsList create() => NotificationsList();
}

String _$notificationsListHash() => r'ed236b0d66f237db59c8ac4c63a30752ba9ca2b7';

abstract class _$NotificationsList
    extends $AsyncNotifier<List<AppNotification>> {
  FutureOr<List<AppNotification>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<List<AppNotification>>, List<AppNotification>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<AppNotification>>,
                List<AppNotification>
              >,
              AsyncValue<List<AppNotification>>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Filtered list based on the active chip tab

@ProviderFor(filteredNotifications)
final filteredNotificationsProvider = FilteredNotificationsProvider._();

/// Filtered list based on the active chip tab

final class FilteredNotificationsProvider
    extends
        $FunctionalProvider<
          List<AppNotification>,
          List<AppNotification>,
          List<AppNotification>
        >
    with $Provider<List<AppNotification>> {
  /// Filtered list based on the active chip tab
  FilteredNotificationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredNotificationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredNotificationsHash();

  @$internal
  @override
  $ProviderElement<List<AppNotification>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<AppNotification> create(Ref ref) {
    return filteredNotifications(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<AppNotification> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<AppNotification>>(value),
    );
  }
}

String _$filteredNotificationsHash() =>
    r'5e0a6a226b81f1c042ead3f2c4ab180024bafb0a';

/// Count of unread notifications — used by the bell badge in the app bar

@ProviderFor(unreadNotificationsCount)
final unreadNotificationsCountProvider = UnreadNotificationsCountProvider._();

/// Count of unread notifications — used by the bell badge in the app bar

final class UnreadNotificationsCountProvider
    extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Count of unread notifications — used by the bell badge in the app bar
  UnreadNotificationsCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadNotificationsCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadNotificationsCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadNotificationsCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadNotificationsCountHash() =>
    r'96e8509639c717dcfa11b5875b2237dc3e8e9d1e';

/// Groups the filtered list into date buckets: Today / Yesterday / Earlier

@ProviderFor(groupedNotifications)
final groupedNotificationsProvider = GroupedNotificationsProvider._();

/// Groups the filtered list into date buckets: Today / Yesterday / Earlier

final class GroupedNotificationsProvider
    extends
        $FunctionalProvider<
          Map<String, List<AppNotification>>,
          Map<String, List<AppNotification>>,
          Map<String, List<AppNotification>>
        >
    with $Provider<Map<String, List<AppNotification>>> {
  /// Groups the filtered list into date buckets: Today / Yesterday / Earlier
  GroupedNotificationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'groupedNotificationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$groupedNotificationsHash();

  @$internal
  @override
  $ProviderElement<Map<String, List<AppNotification>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, List<AppNotification>> create(Ref ref) {
    return groupedNotifications(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, List<AppNotification>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, List<AppNotification>>>(
        value,
      ),
    );
  }
}

String _$groupedNotificationsHash() =>
    r'71802bf549614faf8bf525b3214ba1a0c3b3baf3';
