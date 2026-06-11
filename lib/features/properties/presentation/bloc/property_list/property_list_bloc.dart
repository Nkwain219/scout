import 'package:equatable/equatable.dart';
import '../../../domain/entities/property.dart';
import '../../../domain/repositories/property_repository.dart';

abstract class PropertyListEvent extends Equatable {
  const PropertyListEvent();
  @override
  List<Object?> get props => [];
}

class LoadPropertiesEvent extends PropertyListEvent {
  final PropertyFilter? filter;
  final String? sortBy;
  const LoadPropertiesEvent({this.filter, this.sortBy});
  @override
  List<Object?> get props => [filter, sortBy];
}

class LoadMorePropertiesEvent extends PropertyListEvent {
  const LoadMorePropertiesEvent();
}

class RefreshPropertiesEvent extends PropertyListEvent {
  const RefreshPropertiesEvent();
}

class FilterPropertiesEvent extends PropertyListEvent {
  final PropertyFilter filter;
  const FilterPropertiesEvent({required this.filter});
  @override
  List<Object?> get props => [filter];
}

class SortPropertiesEvent extends PropertyListEvent {
  final String sortBy;
  const SortPropertiesEvent({required this.sortBy});
  @override
  List<Object?> get props => [sortBy];
}

class SearchPropertiesEvent extends PropertyListEvent {
  final String query;
  const SearchPropertiesEvent({required this.query});
  @override
  List<Object?> get props => [query];
}

// States
abstract class PropertyListState extends Equatable {
  const PropertyListState();
  @override
  List<Object?> get props => [];
}

class PropertyListInitialState extends PropertyListState {
  const PropertyListInitialState();
}

class PropertyListLoadingState extends PropertyListState {
  const PropertyListLoadingState();
}

class PropertyListLoadedState extends PropertyListState {
  final List<PropertyEntity> properties;
  final bool hasMore;
  final int currentPage;
  final PropertyFilter? activeFilter;
  final String? sortBy;

  const PropertyListLoadedState({
    required this.properties,
    this.hasMore = false,
    this.currentPage = 1,
    this.activeFilter,
    this.sortBy,
  });

  PropertyListLoadedState copyWith({
    List<PropertyEntity>? properties,
    bool? hasMore,
    int? currentPage,
    PropertyFilter? activeFilter,
    String? sortBy,
  }) {
    return PropertyListLoadedState(
      properties: properties ?? this.properties,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      activeFilter: activeFilter ?? this.activeFilter,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  @override
  List<Object?> get props => [properties, hasMore, currentPage, sortBy];
}

class PropertyListLoadingMoreState extends PropertyListLoadedState {
  const PropertyListLoadingMoreState({
    required super.properties,
    super.hasMore,
    super.currentPage,
    super.activeFilter,
    super.sortBy,
  });
}

class PropertyListErrorState extends PropertyListState {
  final String message;
  const PropertyListErrorState({required this.message});
  @override
  List<Object?> get props => [message];
}

class PropertyListEmptyState extends PropertyListState {
  const PropertyListEmptyState();
}
