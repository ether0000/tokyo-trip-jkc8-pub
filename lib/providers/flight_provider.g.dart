// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flight_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(flightService)
final flightServiceProvider = FlightServiceProvider._();

final class FlightServiceProvider
    extends $FunctionalProvider<FlightService, FlightService, FlightService>
    with $Provider<FlightService> {
  FlightServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'flightServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$flightServiceHash();

  @$internal
  @override
  $ProviderElement<FlightService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FlightService create(Ref ref) {
    return flightService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FlightService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FlightService>(value),
    );
  }
}

String _$flightServiceHash() => r'79d0b6b051511ab14ef20747dba72f2050c6155b';

@ProviderFor(FlightList)
final flightListProvider = FlightListProvider._();

final class FlightListProvider
    extends $NotifierProvider<FlightList, List<Flight>> {
  FlightListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'flightListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$flightListHash();

  @$internal
  @override
  FlightList create() => FlightList();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Flight> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Flight>>(value),
    );
  }
}

String _$flightListHash() => r'1df9bc414a0c976bd328a0983bd61c9f03656f52';

abstract class _$FlightList extends $Notifier<List<Flight>> {
  List<Flight> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<List<Flight>, List<Flight>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<Flight>, List<Flight>>,
              List<Flight>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
