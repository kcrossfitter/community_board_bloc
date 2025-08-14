part of 'search_bloc.dart';

sealed class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object> get props => [];
}

final class SearchQueryChanged extends SearchEvent {
  const SearchQueryChanged({required this.query});

  final String query;

  @override
  List<Object> get props => [query];
}

final class SearchTabChanged extends SearchEvent {
  const SearchTabChanged({required this.tabIndex});

  final int tabIndex;

  @override
  List<Object> get props => [tabIndex];
}

final class _SearchExecutionTriggered extends SearchEvent {
  const _SearchExecutionTriggered({required this.query});

  final String query;

  @override
  List<Object> get props => [query];
}

// EventBus 구독을 위한 내부 이벤트들
final class _ProfileBusEventReceived extends SearchEvent {
  const _ProfileBusEventReceived({required this.event});

  final ProfileBusEvent event;

  @override
  List<Object> get props => [event];
}

final class _PostBusEventReceived extends SearchEvent {
  const _PostBusEventReceived({required this.event});

  final PostBusEvent event;

  @override
  List<Object> get props => [event];
}
