// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'itinerary_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DailyItinerary {

 String get id; String get tripId; DateTime get date; int get dayNumber; List<TravelEvent> get events;
/// Create a copy of DailyItinerary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyItineraryCopyWith<DailyItinerary> get copyWith => _$DailyItineraryCopyWithImpl<DailyItinerary>(this as DailyItinerary, _$identity);

  /// Serializes this DailyItinerary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyItinerary&&(identical(other.id, id) || other.id == id)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.date, date) || other.date == date)&&(identical(other.dayNumber, dayNumber) || other.dayNumber == dayNumber)&&const DeepCollectionEquality().equals(other.events, events));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,tripId,date,dayNumber,const DeepCollectionEquality().hash(events));

@override
String toString() {
  return 'DailyItinerary(id: $id, tripId: $tripId, date: $date, dayNumber: $dayNumber, events: $events)';
}


}

/// @nodoc
abstract mixin class $DailyItineraryCopyWith<$Res>  {
  factory $DailyItineraryCopyWith(DailyItinerary value, $Res Function(DailyItinerary) _then) = _$DailyItineraryCopyWithImpl;
@useResult
$Res call({
 String id, String tripId, DateTime date, int dayNumber, List<TravelEvent> events
});




}
/// @nodoc
class _$DailyItineraryCopyWithImpl<$Res>
    implements $DailyItineraryCopyWith<$Res> {
  _$DailyItineraryCopyWithImpl(this._self, this._then);

  final DailyItinerary _self;
  final $Res Function(DailyItinerary) _then;

/// Create a copy of DailyItinerary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tripId = null,Object? date = null,Object? dayNumber = null,Object? events = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,dayNumber: null == dayNumber ? _self.dayNumber : dayNumber // ignore: cast_nullable_to_non_nullable
as int,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<TravelEvent>,
  ));
}

}


/// Adds pattern-matching-related methods to [DailyItinerary].
extension DailyItineraryPatterns on DailyItinerary {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyItinerary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyItinerary() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyItinerary value)  $default,){
final _that = this;
switch (_that) {
case _DailyItinerary():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyItinerary value)?  $default,){
final _that = this;
switch (_that) {
case _DailyItinerary() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tripId,  DateTime date,  int dayNumber,  List<TravelEvent> events)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyItinerary() when $default != null:
return $default(_that.id,_that.tripId,_that.date,_that.dayNumber,_that.events);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tripId,  DateTime date,  int dayNumber,  List<TravelEvent> events)  $default,) {final _that = this;
switch (_that) {
case _DailyItinerary():
return $default(_that.id,_that.tripId,_that.date,_that.dayNumber,_that.events);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tripId,  DateTime date,  int dayNumber,  List<TravelEvent> events)?  $default,) {final _that = this;
switch (_that) {
case _DailyItinerary() when $default != null:
return $default(_that.id,_that.tripId,_that.date,_that.dayNumber,_that.events);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _DailyItinerary implements DailyItinerary {
  const _DailyItinerary({required this.id, required this.tripId, required this.date, required this.dayNumber, final  List<TravelEvent> events = const []}): _events = events;
  factory _DailyItinerary.fromJson(Map<String, dynamic> json) => _$DailyItineraryFromJson(json);

@override final  String id;
@override final  String tripId;
@override final  DateTime date;
@override final  int dayNumber;
 final  List<TravelEvent> _events;
@override@JsonKey() List<TravelEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}


/// Create a copy of DailyItinerary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyItineraryCopyWith<_DailyItinerary> get copyWith => __$DailyItineraryCopyWithImpl<_DailyItinerary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DailyItineraryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyItinerary&&(identical(other.id, id) || other.id == id)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.date, date) || other.date == date)&&(identical(other.dayNumber, dayNumber) || other.dayNumber == dayNumber)&&const DeepCollectionEquality().equals(other._events, _events));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,tripId,date,dayNumber,const DeepCollectionEquality().hash(_events));

@override
String toString() {
  return 'DailyItinerary(id: $id, tripId: $tripId, date: $date, dayNumber: $dayNumber, events: $events)';
}


}

/// @nodoc
abstract mixin class _$DailyItineraryCopyWith<$Res> implements $DailyItineraryCopyWith<$Res> {
  factory _$DailyItineraryCopyWith(_DailyItinerary value, $Res Function(_DailyItinerary) _then) = __$DailyItineraryCopyWithImpl;
@override @useResult
$Res call({
 String id, String tripId, DateTime date, int dayNumber, List<TravelEvent> events
});




}
/// @nodoc
class __$DailyItineraryCopyWithImpl<$Res>
    implements _$DailyItineraryCopyWith<$Res> {
  __$DailyItineraryCopyWithImpl(this._self, this._then);

  final _DailyItinerary _self;
  final $Res Function(_DailyItinerary) _then;

/// Create a copy of DailyItinerary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tripId = null,Object? date = null,Object? dayNumber = null,Object? events = null,}) {
  return _then(_DailyItinerary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,dayNumber: null == dayNumber ? _self.dayNumber : dayNumber // ignore: cast_nullable_to_non_nullable
as int,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<TravelEvent>,
  ));
}


}


/// @nodoc
mixin _$ItineraryTodo {

 String get id; String get title; String? get assigneeId; String? get notes; bool get isCompleted;
/// Create a copy of ItineraryTodo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItineraryTodoCopyWith<ItineraryTodo> get copyWith => _$ItineraryTodoCopyWithImpl<ItineraryTodo>(this as ItineraryTodo, _$identity);

  /// Serializes this ItineraryTodo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItineraryTodo&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,assigneeId,notes,isCompleted);

@override
String toString() {
  return 'ItineraryTodo(id: $id, title: $title, assigneeId: $assigneeId, notes: $notes, isCompleted: $isCompleted)';
}


}

/// @nodoc
abstract mixin class $ItineraryTodoCopyWith<$Res>  {
  factory $ItineraryTodoCopyWith(ItineraryTodo value, $Res Function(ItineraryTodo) _then) = _$ItineraryTodoCopyWithImpl;
@useResult
$Res call({
 String id, String title, String? assigneeId, String? notes, bool isCompleted
});




}
/// @nodoc
class _$ItineraryTodoCopyWithImpl<$Res>
    implements $ItineraryTodoCopyWith<$Res> {
  _$ItineraryTodoCopyWithImpl(this._self, this._then);

  final ItineraryTodo _self;
  final $Res Function(ItineraryTodo) _then;

/// Create a copy of ItineraryTodo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? assigneeId = freezed,Object? notes = freezed,Object? isCompleted = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ItineraryTodo].
extension ItineraryTodoPatterns on ItineraryTodo {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItineraryTodo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItineraryTodo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItineraryTodo value)  $default,){
final _that = this;
switch (_that) {
case _ItineraryTodo():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItineraryTodo value)?  $default,){
final _that = this;
switch (_that) {
case _ItineraryTodo() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String? assigneeId,  String? notes,  bool isCompleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItineraryTodo() when $default != null:
return $default(_that.id,_that.title,_that.assigneeId,_that.notes,_that.isCompleted);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String? assigneeId,  String? notes,  bool isCompleted)  $default,) {final _that = this;
switch (_that) {
case _ItineraryTodo():
return $default(_that.id,_that.title,_that.assigneeId,_that.notes,_that.isCompleted);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String? assigneeId,  String? notes,  bool isCompleted)?  $default,) {final _that = this;
switch (_that) {
case _ItineraryTodo() when $default != null:
return $default(_that.id,_that.title,_that.assigneeId,_that.notes,_that.isCompleted);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ItineraryTodo implements ItineraryTodo {
  const _ItineraryTodo({required this.id, required this.title, this.assigneeId, this.notes, this.isCompleted = false});
  factory _ItineraryTodo.fromJson(Map<String, dynamic> json) => _$ItineraryTodoFromJson(json);

@override final  String id;
@override final  String title;
@override final  String? assigneeId;
@override final  String? notes;
@override@JsonKey() final  bool isCompleted;

/// Create a copy of ItineraryTodo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItineraryTodoCopyWith<_ItineraryTodo> get copyWith => __$ItineraryTodoCopyWithImpl<_ItineraryTodo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItineraryTodoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItineraryTodo&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,assigneeId,notes,isCompleted);

@override
String toString() {
  return 'ItineraryTodo(id: $id, title: $title, assigneeId: $assigneeId, notes: $notes, isCompleted: $isCompleted)';
}


}

/// @nodoc
abstract mixin class _$ItineraryTodoCopyWith<$Res> implements $ItineraryTodoCopyWith<$Res> {
  factory _$ItineraryTodoCopyWith(_ItineraryTodo value, $Res Function(_ItineraryTodo) _then) = __$ItineraryTodoCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String? assigneeId, String? notes, bool isCompleted
});




}
/// @nodoc
class __$ItineraryTodoCopyWithImpl<$Res>
    implements _$ItineraryTodoCopyWith<$Res> {
  __$ItineraryTodoCopyWithImpl(this._self, this._then);

  final _ItineraryTodo _self;
  final $Res Function(_ItineraryTodo) _then;

/// Create a copy of ItineraryTodo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? assigneeId = freezed,Object? notes = freezed,Object? isCompleted = null,}) {
  return _then(_ItineraryTodo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$TravelEvent {

 String get id; DateTime get startTime; DateTime get endTime; String get title; String get location; bool get isAnytime; String? get placeId; double? get lat; double? get lng; String? get googleMapUrl; String? get notes; int get orderIndex; String? get lastEditedBy; DateTime? get lastEditedAt; List<ItineraryTodo> get todos;
/// Create a copy of TravelEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TravelEventCopyWith<TravelEvent> get copyWith => _$TravelEventCopyWithImpl<TravelEvent>(this as TravelEvent, _$identity);

  /// Serializes this TravelEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TravelEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.title, title) || other.title == title)&&(identical(other.location, location) || other.location == location)&&(identical(other.isAnytime, isAnytime) || other.isAnytime == isAnytime)&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.googleMapUrl, googleMapUrl) || other.googleMapUrl == googleMapUrl)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.orderIndex, orderIndex) || other.orderIndex == orderIndex)&&(identical(other.lastEditedBy, lastEditedBy) || other.lastEditedBy == lastEditedBy)&&(identical(other.lastEditedAt, lastEditedAt) || other.lastEditedAt == lastEditedAt)&&const DeepCollectionEquality().equals(other.todos, todos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,startTime,endTime,title,location,isAnytime,placeId,lat,lng,googleMapUrl,notes,orderIndex,lastEditedBy,lastEditedAt,const DeepCollectionEquality().hash(todos));

@override
String toString() {
  return 'TravelEvent(id: $id, startTime: $startTime, endTime: $endTime, title: $title, location: $location, isAnytime: $isAnytime, placeId: $placeId, lat: $lat, lng: $lng, googleMapUrl: $googleMapUrl, notes: $notes, orderIndex: $orderIndex, lastEditedBy: $lastEditedBy, lastEditedAt: $lastEditedAt, todos: $todos)';
}


}

/// @nodoc
abstract mixin class $TravelEventCopyWith<$Res>  {
  factory $TravelEventCopyWith(TravelEvent value, $Res Function(TravelEvent) _then) = _$TravelEventCopyWithImpl;
@useResult
$Res call({
 String id, DateTime startTime, DateTime endTime, String title, String location, bool isAnytime, String? placeId, double? lat, double? lng, String? googleMapUrl, String? notes, int orderIndex, String? lastEditedBy, DateTime? lastEditedAt, List<ItineraryTodo> todos
});




}
/// @nodoc
class _$TravelEventCopyWithImpl<$Res>
    implements $TravelEventCopyWith<$Res> {
  _$TravelEventCopyWithImpl(this._self, this._then);

  final TravelEvent _self;
  final $Res Function(TravelEvent) _then;

/// Create a copy of TravelEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? startTime = null,Object? endTime = null,Object? title = null,Object? location = null,Object? isAnytime = null,Object? placeId = freezed,Object? lat = freezed,Object? lng = freezed,Object? googleMapUrl = freezed,Object? notes = freezed,Object? orderIndex = null,Object? lastEditedBy = freezed,Object? lastEditedAt = freezed,Object? todos = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as DateTime,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as DateTime,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,isAnytime: null == isAnytime ? _self.isAnytime : isAnytime // ignore: cast_nullable_to_non_nullable
as bool,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,googleMapUrl: freezed == googleMapUrl ? _self.googleMapUrl : googleMapUrl // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,orderIndex: null == orderIndex ? _self.orderIndex : orderIndex // ignore: cast_nullable_to_non_nullable
as int,lastEditedBy: freezed == lastEditedBy ? _self.lastEditedBy : lastEditedBy // ignore: cast_nullable_to_non_nullable
as String?,lastEditedAt: freezed == lastEditedAt ? _self.lastEditedAt : lastEditedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,todos: null == todos ? _self.todos : todos // ignore: cast_nullable_to_non_nullable
as List<ItineraryTodo>,
  ));
}

}


/// Adds pattern-matching-related methods to [TravelEvent].
extension TravelEventPatterns on TravelEvent {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TravelEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TravelEvent() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TravelEvent value)  $default,){
final _that = this;
switch (_that) {
case _TravelEvent():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TravelEvent value)?  $default,){
final _that = this;
switch (_that) {
case _TravelEvent() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime startTime,  DateTime endTime,  String title,  String location,  bool isAnytime,  String? placeId,  double? lat,  double? lng,  String? googleMapUrl,  String? notes,  int orderIndex,  String? lastEditedBy,  DateTime? lastEditedAt,  List<ItineraryTodo> todos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TravelEvent() when $default != null:
return $default(_that.id,_that.startTime,_that.endTime,_that.title,_that.location,_that.isAnytime,_that.placeId,_that.lat,_that.lng,_that.googleMapUrl,_that.notes,_that.orderIndex,_that.lastEditedBy,_that.lastEditedAt,_that.todos);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime startTime,  DateTime endTime,  String title,  String location,  bool isAnytime,  String? placeId,  double? lat,  double? lng,  String? googleMapUrl,  String? notes,  int orderIndex,  String? lastEditedBy,  DateTime? lastEditedAt,  List<ItineraryTodo> todos)  $default,) {final _that = this;
switch (_that) {
case _TravelEvent():
return $default(_that.id,_that.startTime,_that.endTime,_that.title,_that.location,_that.isAnytime,_that.placeId,_that.lat,_that.lng,_that.googleMapUrl,_that.notes,_that.orderIndex,_that.lastEditedBy,_that.lastEditedAt,_that.todos);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime startTime,  DateTime endTime,  String title,  String location,  bool isAnytime,  String? placeId,  double? lat,  double? lng,  String? googleMapUrl,  String? notes,  int orderIndex,  String? lastEditedBy,  DateTime? lastEditedAt,  List<ItineraryTodo> todos)?  $default,) {final _that = this;
switch (_that) {
case _TravelEvent() when $default != null:
return $default(_that.id,_that.startTime,_that.endTime,_that.title,_that.location,_that.isAnytime,_that.placeId,_that.lat,_that.lng,_that.googleMapUrl,_that.notes,_that.orderIndex,_that.lastEditedBy,_that.lastEditedAt,_that.todos);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _TravelEvent implements TravelEvent {
  const _TravelEvent({required this.id, required this.startTime, required this.endTime, required this.title, required this.location, this.isAnytime = false, this.placeId, this.lat, this.lng, this.googleMapUrl, this.notes, required this.orderIndex, this.lastEditedBy, this.lastEditedAt, final  List<ItineraryTodo> todos = const []}): _todos = todos;
  factory _TravelEvent.fromJson(Map<String, dynamic> json) => _$TravelEventFromJson(json);

@override final  String id;
@override final  DateTime startTime;
@override final  DateTime endTime;
@override final  String title;
@override final  String location;
@override@JsonKey() final  bool isAnytime;
@override final  String? placeId;
@override final  double? lat;
@override final  double? lng;
@override final  String? googleMapUrl;
@override final  String? notes;
@override final  int orderIndex;
@override final  String? lastEditedBy;
@override final  DateTime? lastEditedAt;
 final  List<ItineraryTodo> _todos;
@override@JsonKey() List<ItineraryTodo> get todos {
  if (_todos is EqualUnmodifiableListView) return _todos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_todos);
}


/// Create a copy of TravelEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TravelEventCopyWith<_TravelEvent> get copyWith => __$TravelEventCopyWithImpl<_TravelEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TravelEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TravelEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.title, title) || other.title == title)&&(identical(other.location, location) || other.location == location)&&(identical(other.isAnytime, isAnytime) || other.isAnytime == isAnytime)&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.googleMapUrl, googleMapUrl) || other.googleMapUrl == googleMapUrl)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.orderIndex, orderIndex) || other.orderIndex == orderIndex)&&(identical(other.lastEditedBy, lastEditedBy) || other.lastEditedBy == lastEditedBy)&&(identical(other.lastEditedAt, lastEditedAt) || other.lastEditedAt == lastEditedAt)&&const DeepCollectionEquality().equals(other._todos, _todos));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,startTime,endTime,title,location,isAnytime,placeId,lat,lng,googleMapUrl,notes,orderIndex,lastEditedBy,lastEditedAt,const DeepCollectionEquality().hash(_todos));

@override
String toString() {
  return 'TravelEvent(id: $id, startTime: $startTime, endTime: $endTime, title: $title, location: $location, isAnytime: $isAnytime, placeId: $placeId, lat: $lat, lng: $lng, googleMapUrl: $googleMapUrl, notes: $notes, orderIndex: $orderIndex, lastEditedBy: $lastEditedBy, lastEditedAt: $lastEditedAt, todos: $todos)';
}


}

/// @nodoc
abstract mixin class _$TravelEventCopyWith<$Res> implements $TravelEventCopyWith<$Res> {
  factory _$TravelEventCopyWith(_TravelEvent value, $Res Function(_TravelEvent) _then) = __$TravelEventCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime startTime, DateTime endTime, String title, String location, bool isAnytime, String? placeId, double? lat, double? lng, String? googleMapUrl, String? notes, int orderIndex, String? lastEditedBy, DateTime? lastEditedAt, List<ItineraryTodo> todos
});




}
/// @nodoc
class __$TravelEventCopyWithImpl<$Res>
    implements _$TravelEventCopyWith<$Res> {
  __$TravelEventCopyWithImpl(this._self, this._then);

  final _TravelEvent _self;
  final $Res Function(_TravelEvent) _then;

/// Create a copy of TravelEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? startTime = null,Object? endTime = null,Object? title = null,Object? location = null,Object? isAnytime = null,Object? placeId = freezed,Object? lat = freezed,Object? lng = freezed,Object? googleMapUrl = freezed,Object? notes = freezed,Object? orderIndex = null,Object? lastEditedBy = freezed,Object? lastEditedAt = freezed,Object? todos = null,}) {
  return _then(_TravelEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as DateTime,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as DateTime,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,isAnytime: null == isAnytime ? _self.isAnytime : isAnytime // ignore: cast_nullable_to_non_nullable
as bool,placeId: freezed == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String?,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,googleMapUrl: freezed == googleMapUrl ? _self.googleMapUrl : googleMapUrl // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,orderIndex: null == orderIndex ? _self.orderIndex : orderIndex // ignore: cast_nullable_to_non_nullable
as int,lastEditedBy: freezed == lastEditedBy ? _self.lastEditedBy : lastEditedBy // ignore: cast_nullable_to_non_nullable
as String?,lastEditedAt: freezed == lastEditedAt ? _self.lastEditedAt : lastEditedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,todos: null == todos ? _self._todos : todos // ignore: cast_nullable_to_non_nullable
as List<ItineraryTodo>,
  ));
}


}

// dart format on
