/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:fuglekasse_server/src/generated/birdhouses/birdhouse.dart'
    as _icducql2;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'birdhouses/birdhouse.dart' as _icncvgiz;
import 'birdhouses/birdhouse_visibility.dart' as _ie6poxz0;
import 'birdhouses/camera.dart' as _i34dlj7l;
import 'birdhouses/stream_info.dart' as _icq6bnw1;
export 'birdhouses/birdhouse.dart';
export 'birdhouses/birdhouse_visibility.dart';
export 'birdhouses/camera.dart';
export 'birdhouses/stream_info.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_icncvgiz.Birdhouse>,
          _is.getType<_ie6poxz0.BirdhouseVisibility>,
          _is.getType<_i34dlj7l.Camera>,
          _is.getType<_icq6bnw1.StreamInfo>,
          _is.getType<_icncvgiz.Birdhouse?>,
          _is.getType<_ie6poxz0.BirdhouseVisibility?>,
          _is.getType<_i34dlj7l.Camera?>,
          _is.getType<_icq6bnw1.StreamInfo?>,
          _is.getType<List<_icducql2.Birdhouse>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'Birdhouse',
          'BirdhouseVisibility',
          'Camera',
          'StreamInfo',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'birdhouse',
      dartName: 'Birdhouse',
      schema: 'public',
      module: 'fuglekasse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'slug',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'visibility',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:BirdhouseVisibility',
          columnDefault: '\'private\'',
        ),
        _isp.ColumnDefinition(
          name: 'area',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'birdhouse_slug_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'slug',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'camera',
      dartName: 'Camera',
      schema: 'public',
      module: 'fuglekasse',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'birdhouseId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'enabled',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'streamPath',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'camera_fk_0',
          columns: ['birdhouseId'],
          referenceTable: 'birdhouse',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'camera_stream_path_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'streamPath',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'camera_birdhouse_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'birdhouseId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _icncvgiz.Birdhouse) {
      return _icncvgiz.Birdhouse.fromJson(data) as T;
    }
    if (t == _ie6poxz0.BirdhouseVisibility) {
      return _ie6poxz0.BirdhouseVisibility.fromJson(data) as T;
    }
    if (t == _i34dlj7l.Camera) {
      return _i34dlj7l.Camera.fromJson(data) as T;
    }
    if (t == _icq6bnw1.StreamInfo) {
      return _icq6bnw1.StreamInfo.fromJson(data) as T;
    }
    if (t == _is.getType<_icncvgiz.Birdhouse?>()) {
      return (data != null ? _icncvgiz.Birdhouse.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ie6poxz0.BirdhouseVisibility?>()) {
      return (data != null
              ? _ie6poxz0.BirdhouseVisibility.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i34dlj7l.Camera?>()) {
      return (data != null ? _i34dlj7l.Camera.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_icq6bnw1.StreamInfo?>()) {
      return (data != null ? _icq6bnw1.StreamInfo.fromJson(data) : null) as T;
    }
    if (t == List<_icducql2.Birdhouse>) {
      return (data as List)
              .map((e) => deserialize<_icducql2.Birdhouse>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _icncvgiz.Birdhouse => 'Birdhouse',
      _ie6poxz0.BirdhouseVisibility => 'BirdhouseVisibility',
      _i34dlj7l.Camera => 'Camera',
      _icq6bnw1.StreamInfo => 'StreamInfo',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('fuglekasse.', '');
    }

    switch (data) {
      case _icncvgiz.Birdhouse():
        return 'Birdhouse';
      case _ie6poxz0.BirdhouseVisibility():
        return 'BirdhouseVisibility';
      case _i34dlj7l.Camera():
        return 'Camera';
      case _icq6bnw1.StreamInfo():
        return 'StreamInfo';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Birdhouse') {
      return deserialize<_icncvgiz.Birdhouse>(data['data']);
    }
    if (dataClassName == 'BirdhouseVisibility') {
      return deserialize<_ie6poxz0.BirdhouseVisibility>(data['data']);
    }
    if (dataClassName == 'Camera') {
      return deserialize<_i34dlj7l.Camera>(data['data']);
    }
    if (dataClassName == 'StreamInfo') {
      return deserialize<_icq6bnw1.StreamInfo>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('fuglekasse', this);
    _iacs.Protocol().registerHostProtocol('fuglekasse', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _icncvgiz.Birdhouse:
        return _icncvgiz.Birdhouse.t;
      case _i34dlj7l.Camera:
        return _i34dlj7l.Camera.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'fuglekasse';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
