// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'datenbank.dart';

// ignore_for_file: type=lint
class $BereicheTable extends Bereiche
    with TableInfo<$BereicheTable, BereichZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BereicheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reihenfolgeMeta = const VerificationMeta(
    'reihenfolge',
  );
  @override
  late final GeneratedColumn<String> reihenfolge = GeneratedColumn<String>(
    'reihenfolge',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _geloeschtAmMeta = const VerificationMeta(
    'geloeschtAm',
  );
  @override
  late final GeneratedColumn<DateTime> geloeschtAm = GeneratedColumn<DateTime>(
    'geloescht_am',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, reihenfolge, geloeschtAm];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bereiche';
  @override
  VerificationContext validateIntegrity(
    Insertable<BereichZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('reihenfolge')) {
      context.handle(
        _reihenfolgeMeta,
        reihenfolge.isAcceptableOrUnknown(
          data['reihenfolge']!,
          _reihenfolgeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reihenfolgeMeta);
    }
    if (data.containsKey('geloescht_am')) {
      context.handle(
        _geloeschtAmMeta,
        geloeschtAm.isAcceptableOrUnknown(
          data['geloescht_am']!,
          _geloeschtAmMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BereichZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BereichZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      reihenfolge: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reihenfolge'],
      )!,
      geloeschtAm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}geloescht_am'],
      ),
    );
  }

  @override
  $BereicheTable createAlias(String alias) {
    return $BereicheTable(attachedDatabase, alias);
  }
}

class BereichZeile extends DataClass implements Insertable<BereichZeile> {
  final String id;
  final String name;
  final String reihenfolge;
  final DateTime? geloeschtAm;
  const BereichZeile({
    required this.id,
    required this.name,
    required this.reihenfolge,
    this.geloeschtAm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['reihenfolge'] = Variable<String>(reihenfolge);
    if (!nullToAbsent || geloeschtAm != null) {
      map['geloescht_am'] = Variable<DateTime>(geloeschtAm);
    }
    return map;
  }

  BereicheCompanion toCompanion(bool nullToAbsent) {
    return BereicheCompanion(
      id: Value(id),
      name: Value(name),
      reihenfolge: Value(reihenfolge),
      geloeschtAm: geloeschtAm == null && nullToAbsent
          ? const Value.absent()
          : Value(geloeschtAm),
    );
  }

  factory BereichZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BereichZeile(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      reihenfolge: serializer.fromJson<String>(json['reihenfolge']),
      geloeschtAm: serializer.fromJson<DateTime?>(json['geloeschtAm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'reihenfolge': serializer.toJson<String>(reihenfolge),
      'geloeschtAm': serializer.toJson<DateTime?>(geloeschtAm),
    };
  }

  BereichZeile copyWith({
    String? id,
    String? name,
    String? reihenfolge,
    Value<DateTime?> geloeschtAm = const Value.absent(),
  }) => BereichZeile(
    id: id ?? this.id,
    name: name ?? this.name,
    reihenfolge: reihenfolge ?? this.reihenfolge,
    geloeschtAm: geloeschtAm.present ? geloeschtAm.value : this.geloeschtAm,
  );
  BereichZeile copyWithCompanion(BereicheCompanion data) {
    return BereichZeile(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      reihenfolge: data.reihenfolge.present
          ? data.reihenfolge.value
          : this.reihenfolge,
      geloeschtAm: data.geloeschtAm.present
          ? data.geloeschtAm.value
          : this.geloeschtAm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BereichZeile(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('reihenfolge: $reihenfolge, ')
          ..write('geloeschtAm: $geloeschtAm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, reihenfolge, geloeschtAm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BereichZeile &&
          other.id == this.id &&
          other.name == this.name &&
          other.reihenfolge == this.reihenfolge &&
          other.geloeschtAm == this.geloeschtAm);
}

class BereicheCompanion extends UpdateCompanion<BereichZeile> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> reihenfolge;
  final Value<DateTime?> geloeschtAm;
  final Value<int> rowid;
  const BereicheCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.reihenfolge = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BereicheCompanion.insert({
    required String id,
    required String name,
    required String reihenfolge,
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       reihenfolge = Value(reihenfolge);
  static Insertable<BereichZeile> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? reihenfolge,
    Expression<DateTime>? geloeschtAm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (reihenfolge != null) 'reihenfolge': reihenfolge,
      if (geloeschtAm != null) 'geloescht_am': geloeschtAm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BereicheCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? reihenfolge,
    Value<DateTime?>? geloeschtAm,
    Value<int>? rowid,
  }) {
    return BereicheCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      reihenfolge: reihenfolge ?? this.reihenfolge,
      geloeschtAm: geloeschtAm ?? this.geloeschtAm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (reihenfolge.present) {
      map['reihenfolge'] = Variable<String>(reihenfolge.value);
    }
    if (geloeschtAm.present) {
      map['geloescht_am'] = Variable<DateTime>(geloeschtAm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BereicheCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('reihenfolge: $reihenfolge, ')
          ..write('geloeschtAm: $geloeschtAm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProjekteTable extends Projekte
    with TableInfo<$ProjekteTable, ProjektZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjekteTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bereichIdMeta = const VerificationMeta(
    'bereichId',
  );
  @override
  late final GeneratedColumn<String> bereichId = GeneratedColumn<String>(
    'bereich_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _farbeMeta = const VerificationMeta('farbe');
  @override
  late final GeneratedColumn<int> farbe = GeneratedColumn<int>(
    'farbe',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reihenfolgeMeta = const VerificationMeta(
    'reihenfolge',
  );
  @override
  late final GeneratedColumn<String> reihenfolge = GeneratedColumn<String>(
    'reihenfolge',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _zieldatumMeta = const VerificationMeta(
    'zieldatum',
  );
  @override
  late final GeneratedColumn<DateTime> zieldatum = GeneratedColumn<DateTime>(
    'zieldatum',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _geloeschtAmMeta = const VerificationMeta(
    'geloeschtAm',
  );
  @override
  late final GeneratedColumn<DateTime> geloeschtAm = GeneratedColumn<DateTime>(
    'geloescht_am',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bereichId,
    name,
    farbe,
    reihenfolge,
    zieldatum,
    geloeschtAm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projekte';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProjektZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('bereich_id')) {
      context.handle(
        _bereichIdMeta,
        bereichId.isAcceptableOrUnknown(data['bereich_id']!, _bereichIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bereichIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('farbe')) {
      context.handle(
        _farbeMeta,
        farbe.isAcceptableOrUnknown(data['farbe']!, _farbeMeta),
      );
    } else if (isInserting) {
      context.missing(_farbeMeta);
    }
    if (data.containsKey('reihenfolge')) {
      context.handle(
        _reihenfolgeMeta,
        reihenfolge.isAcceptableOrUnknown(
          data['reihenfolge']!,
          _reihenfolgeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reihenfolgeMeta);
    }
    if (data.containsKey('zieldatum')) {
      context.handle(
        _zieldatumMeta,
        zieldatum.isAcceptableOrUnknown(data['zieldatum']!, _zieldatumMeta),
      );
    }
    if (data.containsKey('geloescht_am')) {
      context.handle(
        _geloeschtAmMeta,
        geloeschtAm.isAcceptableOrUnknown(
          data['geloescht_am']!,
          _geloeschtAmMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProjektZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjektZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      bereichId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bereich_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      farbe: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}farbe'],
      )!,
      reihenfolge: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reihenfolge'],
      )!,
      zieldatum: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}zieldatum'],
      ),
      geloeschtAm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}geloescht_am'],
      ),
    );
  }

  @override
  $ProjekteTable createAlias(String alias) {
    return $ProjekteTable(attachedDatabase, alias);
  }
}

class ProjektZeile extends DataClass implements Insertable<ProjektZeile> {
  final String id;
  final String bereichId;
  final String name;
  final int farbe;
  final String reihenfolge;
  final DateTime? zieldatum;
  final DateTime? geloeschtAm;
  const ProjektZeile({
    required this.id,
    required this.bereichId,
    required this.name,
    required this.farbe,
    required this.reihenfolge,
    this.zieldatum,
    this.geloeschtAm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['bereich_id'] = Variable<String>(bereichId);
    map['name'] = Variable<String>(name);
    map['farbe'] = Variable<int>(farbe);
    map['reihenfolge'] = Variable<String>(reihenfolge);
    if (!nullToAbsent || zieldatum != null) {
      map['zieldatum'] = Variable<DateTime>(zieldatum);
    }
    if (!nullToAbsent || geloeschtAm != null) {
      map['geloescht_am'] = Variable<DateTime>(geloeschtAm);
    }
    return map;
  }

  ProjekteCompanion toCompanion(bool nullToAbsent) {
    return ProjekteCompanion(
      id: Value(id),
      bereichId: Value(bereichId),
      name: Value(name),
      farbe: Value(farbe),
      reihenfolge: Value(reihenfolge),
      zieldatum: zieldatum == null && nullToAbsent
          ? const Value.absent()
          : Value(zieldatum),
      geloeschtAm: geloeschtAm == null && nullToAbsent
          ? const Value.absent()
          : Value(geloeschtAm),
    );
  }

  factory ProjektZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjektZeile(
      id: serializer.fromJson<String>(json['id']),
      bereichId: serializer.fromJson<String>(json['bereichId']),
      name: serializer.fromJson<String>(json['name']),
      farbe: serializer.fromJson<int>(json['farbe']),
      reihenfolge: serializer.fromJson<String>(json['reihenfolge']),
      zieldatum: serializer.fromJson<DateTime?>(json['zieldatum']),
      geloeschtAm: serializer.fromJson<DateTime?>(json['geloeschtAm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bereichId': serializer.toJson<String>(bereichId),
      'name': serializer.toJson<String>(name),
      'farbe': serializer.toJson<int>(farbe),
      'reihenfolge': serializer.toJson<String>(reihenfolge),
      'zieldatum': serializer.toJson<DateTime?>(zieldatum),
      'geloeschtAm': serializer.toJson<DateTime?>(geloeschtAm),
    };
  }

  ProjektZeile copyWith({
    String? id,
    String? bereichId,
    String? name,
    int? farbe,
    String? reihenfolge,
    Value<DateTime?> zieldatum = const Value.absent(),
    Value<DateTime?> geloeschtAm = const Value.absent(),
  }) => ProjektZeile(
    id: id ?? this.id,
    bereichId: bereichId ?? this.bereichId,
    name: name ?? this.name,
    farbe: farbe ?? this.farbe,
    reihenfolge: reihenfolge ?? this.reihenfolge,
    zieldatum: zieldatum.present ? zieldatum.value : this.zieldatum,
    geloeschtAm: geloeschtAm.present ? geloeschtAm.value : this.geloeschtAm,
  );
  ProjektZeile copyWithCompanion(ProjekteCompanion data) {
    return ProjektZeile(
      id: data.id.present ? data.id.value : this.id,
      bereichId: data.bereichId.present ? data.bereichId.value : this.bereichId,
      name: data.name.present ? data.name.value : this.name,
      farbe: data.farbe.present ? data.farbe.value : this.farbe,
      reihenfolge: data.reihenfolge.present
          ? data.reihenfolge.value
          : this.reihenfolge,
      zieldatum: data.zieldatum.present ? data.zieldatum.value : this.zieldatum,
      geloeschtAm: data.geloeschtAm.present
          ? data.geloeschtAm.value
          : this.geloeschtAm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjektZeile(')
          ..write('id: $id, ')
          ..write('bereichId: $bereichId, ')
          ..write('name: $name, ')
          ..write('farbe: $farbe, ')
          ..write('reihenfolge: $reihenfolge, ')
          ..write('zieldatum: $zieldatum, ')
          ..write('geloeschtAm: $geloeschtAm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bereichId,
    name,
    farbe,
    reihenfolge,
    zieldatum,
    geloeschtAm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjektZeile &&
          other.id == this.id &&
          other.bereichId == this.bereichId &&
          other.name == this.name &&
          other.farbe == this.farbe &&
          other.reihenfolge == this.reihenfolge &&
          other.zieldatum == this.zieldatum &&
          other.geloeschtAm == this.geloeschtAm);
}

class ProjekteCompanion extends UpdateCompanion<ProjektZeile> {
  final Value<String> id;
  final Value<String> bereichId;
  final Value<String> name;
  final Value<int> farbe;
  final Value<String> reihenfolge;
  final Value<DateTime?> zieldatum;
  final Value<DateTime?> geloeschtAm;
  final Value<int> rowid;
  const ProjekteCompanion({
    this.id = const Value.absent(),
    this.bereichId = const Value.absent(),
    this.name = const Value.absent(),
    this.farbe = const Value.absent(),
    this.reihenfolge = const Value.absent(),
    this.zieldatum = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjekteCompanion.insert({
    required String id,
    required String bereichId,
    required String name,
    required int farbe,
    required String reihenfolge,
    this.zieldatum = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       bereichId = Value(bereichId),
       name = Value(name),
       farbe = Value(farbe),
       reihenfolge = Value(reihenfolge);
  static Insertable<ProjektZeile> custom({
    Expression<String>? id,
    Expression<String>? bereichId,
    Expression<String>? name,
    Expression<int>? farbe,
    Expression<String>? reihenfolge,
    Expression<DateTime>? zieldatum,
    Expression<DateTime>? geloeschtAm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bereichId != null) 'bereich_id': bereichId,
      if (name != null) 'name': name,
      if (farbe != null) 'farbe': farbe,
      if (reihenfolge != null) 'reihenfolge': reihenfolge,
      if (zieldatum != null) 'zieldatum': zieldatum,
      if (geloeschtAm != null) 'geloescht_am': geloeschtAm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjekteCompanion copyWith({
    Value<String>? id,
    Value<String>? bereichId,
    Value<String>? name,
    Value<int>? farbe,
    Value<String>? reihenfolge,
    Value<DateTime?>? zieldatum,
    Value<DateTime?>? geloeschtAm,
    Value<int>? rowid,
  }) {
    return ProjekteCompanion(
      id: id ?? this.id,
      bereichId: bereichId ?? this.bereichId,
      name: name ?? this.name,
      farbe: farbe ?? this.farbe,
      reihenfolge: reihenfolge ?? this.reihenfolge,
      zieldatum: zieldatum ?? this.zieldatum,
      geloeschtAm: geloeschtAm ?? this.geloeschtAm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bereichId.present) {
      map['bereich_id'] = Variable<String>(bereichId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (farbe.present) {
      map['farbe'] = Variable<int>(farbe.value);
    }
    if (reihenfolge.present) {
      map['reihenfolge'] = Variable<String>(reihenfolge.value);
    }
    if (zieldatum.present) {
      map['zieldatum'] = Variable<DateTime>(zieldatum.value);
    }
    if (geloeschtAm.present) {
      map['geloescht_am'] = Variable<DateTime>(geloeschtAm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjekteCompanion(')
          ..write('id: $id, ')
          ..write('bereichId: $bereichId, ')
          ..write('name: $name, ')
          ..write('farbe: $farbe, ')
          ..write('reihenfolge: $reihenfolge, ')
          ..write('zieldatum: $zieldatum, ')
          ..write('geloeschtAm: $geloeschtAm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SeitenTable extends Seiten with TableInfo<$SeitenTable, SeiteZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeitenTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projektIdMeta = const VerificationMeta(
    'projektId',
  );
  @override
  late final GeneratedColumn<String> projektId = GeneratedColumn<String>(
    'projekt_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SeitenArt, String> art =
      GeneratedColumn<String>(
        'art',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SeitenArt>($SeitenTable.$converterart);
  static const VerificationMeta _titelMeta = const VerificationMeta('titel');
  @override
  late final GeneratedColumn<String> titel = GeneratedColumn<String>(
    'titel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reihenfolgeMeta = const VerificationMeta(
    'reihenfolge',
  );
  @override
  late final GeneratedColumn<String> reihenfolge = GeneratedColumn<String>(
    'reihenfolge',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _geloeschtAmMeta = const VerificationMeta(
    'geloeschtAm',
  );
  @override
  late final GeneratedColumn<DateTime> geloeschtAm = GeneratedColumn<DateTime>(
    'geloescht_am',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projektId,
    art,
    titel,
    reihenfolge,
    geloeschtAm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'seiten';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeiteZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('projekt_id')) {
      context.handle(
        _projektIdMeta,
        projektId.isAcceptableOrUnknown(data['projekt_id']!, _projektIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projektIdMeta);
    }
    if (data.containsKey('titel')) {
      context.handle(
        _titelMeta,
        titel.isAcceptableOrUnknown(data['titel']!, _titelMeta),
      );
    } else if (isInserting) {
      context.missing(_titelMeta);
    }
    if (data.containsKey('reihenfolge')) {
      context.handle(
        _reihenfolgeMeta,
        reihenfolge.isAcceptableOrUnknown(
          data['reihenfolge']!,
          _reihenfolgeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reihenfolgeMeta);
    }
    if (data.containsKey('geloescht_am')) {
      context.handle(
        _geloeschtAmMeta,
        geloeschtAm.isAcceptableOrUnknown(
          data['geloescht_am']!,
          _geloeschtAmMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SeiteZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeiteZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projektId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}projekt_id'],
      )!,
      art: $SeitenTable.$converterart.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}art'],
        )!,
      ),
      titel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titel'],
      )!,
      reihenfolge: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reihenfolge'],
      )!,
      geloeschtAm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}geloescht_am'],
      ),
    );
  }

  @override
  $SeitenTable createAlias(String alias) {
    return $SeitenTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SeitenArt, String, String> $converterart =
      const EnumNameConverter<SeitenArt>(SeitenArt.values);
}

class SeiteZeile extends DataClass implements Insertable<SeiteZeile> {
  final String id;
  final String projektId;
  final SeitenArt art;
  final String titel;
  final String reihenfolge;
  final DateTime? geloeschtAm;
  const SeiteZeile({
    required this.id,
    required this.projektId,
    required this.art,
    required this.titel,
    required this.reihenfolge,
    this.geloeschtAm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['projekt_id'] = Variable<String>(projektId);
    {
      map['art'] = Variable<String>($SeitenTable.$converterart.toSql(art));
    }
    map['titel'] = Variable<String>(titel);
    map['reihenfolge'] = Variable<String>(reihenfolge);
    if (!nullToAbsent || geloeschtAm != null) {
      map['geloescht_am'] = Variable<DateTime>(geloeschtAm);
    }
    return map;
  }

  SeitenCompanion toCompanion(bool nullToAbsent) {
    return SeitenCompanion(
      id: Value(id),
      projektId: Value(projektId),
      art: Value(art),
      titel: Value(titel),
      reihenfolge: Value(reihenfolge),
      geloeschtAm: geloeschtAm == null && nullToAbsent
          ? const Value.absent()
          : Value(geloeschtAm),
    );
  }

  factory SeiteZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeiteZeile(
      id: serializer.fromJson<String>(json['id']),
      projektId: serializer.fromJson<String>(json['projektId']),
      art: $SeitenTable.$converterart.fromJson(
        serializer.fromJson<String>(json['art']),
      ),
      titel: serializer.fromJson<String>(json['titel']),
      reihenfolge: serializer.fromJson<String>(json['reihenfolge']),
      geloeschtAm: serializer.fromJson<DateTime?>(json['geloeschtAm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projektId': serializer.toJson<String>(projektId),
      'art': serializer.toJson<String>($SeitenTable.$converterart.toJson(art)),
      'titel': serializer.toJson<String>(titel),
      'reihenfolge': serializer.toJson<String>(reihenfolge),
      'geloeschtAm': serializer.toJson<DateTime?>(geloeschtAm),
    };
  }

  SeiteZeile copyWith({
    String? id,
    String? projektId,
    SeitenArt? art,
    String? titel,
    String? reihenfolge,
    Value<DateTime?> geloeschtAm = const Value.absent(),
  }) => SeiteZeile(
    id: id ?? this.id,
    projektId: projektId ?? this.projektId,
    art: art ?? this.art,
    titel: titel ?? this.titel,
    reihenfolge: reihenfolge ?? this.reihenfolge,
    geloeschtAm: geloeschtAm.present ? geloeschtAm.value : this.geloeschtAm,
  );
  SeiteZeile copyWithCompanion(SeitenCompanion data) {
    return SeiteZeile(
      id: data.id.present ? data.id.value : this.id,
      projektId: data.projektId.present ? data.projektId.value : this.projektId,
      art: data.art.present ? data.art.value : this.art,
      titel: data.titel.present ? data.titel.value : this.titel,
      reihenfolge: data.reihenfolge.present
          ? data.reihenfolge.value
          : this.reihenfolge,
      geloeschtAm: data.geloeschtAm.present
          ? data.geloeschtAm.value
          : this.geloeschtAm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeiteZeile(')
          ..write('id: $id, ')
          ..write('projektId: $projektId, ')
          ..write('art: $art, ')
          ..write('titel: $titel, ')
          ..write('reihenfolge: $reihenfolge, ')
          ..write('geloeschtAm: $geloeschtAm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, projektId, art, titel, reihenfolge, geloeschtAm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeiteZeile &&
          other.id == this.id &&
          other.projektId == this.projektId &&
          other.art == this.art &&
          other.titel == this.titel &&
          other.reihenfolge == this.reihenfolge &&
          other.geloeschtAm == this.geloeschtAm);
}

class SeitenCompanion extends UpdateCompanion<SeiteZeile> {
  final Value<String> id;
  final Value<String> projektId;
  final Value<SeitenArt> art;
  final Value<String> titel;
  final Value<String> reihenfolge;
  final Value<DateTime?> geloeschtAm;
  final Value<int> rowid;
  const SeitenCompanion({
    this.id = const Value.absent(),
    this.projektId = const Value.absent(),
    this.art = const Value.absent(),
    this.titel = const Value.absent(),
    this.reihenfolge = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SeitenCompanion.insert({
    required String id,
    required String projektId,
    required SeitenArt art,
    required String titel,
    required String reihenfolge,
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projektId = Value(projektId),
       art = Value(art),
       titel = Value(titel),
       reihenfolge = Value(reihenfolge);
  static Insertable<SeiteZeile> custom({
    Expression<String>? id,
    Expression<String>? projektId,
    Expression<String>? art,
    Expression<String>? titel,
    Expression<String>? reihenfolge,
    Expression<DateTime>? geloeschtAm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projektId != null) 'projekt_id': projektId,
      if (art != null) 'art': art,
      if (titel != null) 'titel': titel,
      if (reihenfolge != null) 'reihenfolge': reihenfolge,
      if (geloeschtAm != null) 'geloescht_am': geloeschtAm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SeitenCompanion copyWith({
    Value<String>? id,
    Value<String>? projektId,
    Value<SeitenArt>? art,
    Value<String>? titel,
    Value<String>? reihenfolge,
    Value<DateTime?>? geloeschtAm,
    Value<int>? rowid,
  }) {
    return SeitenCompanion(
      id: id ?? this.id,
      projektId: projektId ?? this.projektId,
      art: art ?? this.art,
      titel: titel ?? this.titel,
      reihenfolge: reihenfolge ?? this.reihenfolge,
      geloeschtAm: geloeschtAm ?? this.geloeschtAm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projektId.present) {
      map['projekt_id'] = Variable<String>(projektId.value);
    }
    if (art.present) {
      map['art'] = Variable<String>(
        $SeitenTable.$converterart.toSql(art.value),
      );
    }
    if (titel.present) {
      map['titel'] = Variable<String>(titel.value);
    }
    if (reihenfolge.present) {
      map['reihenfolge'] = Variable<String>(reihenfolge.value);
    }
    if (geloeschtAm.present) {
      map['geloescht_am'] = Variable<DateTime>(geloeschtAm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeitenCompanion(')
          ..write('id: $id, ')
          ..write('projektId: $projektId, ')
          ..write('art: $art, ')
          ..write('titel: $titel, ')
          ..write('reihenfolge: $reihenfolge, ')
          ..write('geloeschtAm: $geloeschtAm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AufgabenTable extends Aufgaben
    with TableInfo<$AufgabenTable, AufgabeZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AufgabenTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projektIdMeta = const VerificationMeta(
    'projektId',
  );
  @override
  late final GeneratedColumn<String> projektId = GeneratedColumn<String>(
    'projekt_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elternIdMeta = const VerificationMeta(
    'elternId',
  );
  @override
  late final GeneratedColumn<String> elternId = GeneratedColumn<String>(
    'eltern_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titelMeta = const VerificationMeta('titel');
  @override
  late final GeneratedColumn<String> titel = GeneratedColumn<String>(
    'titel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notizMeta = const VerificationMeta('notiz');
  @override
  late final GeneratedColumn<String> notiz = GeneratedColumn<String>(
    'notiz',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _faelligAmMeta = const VerificationMeta(
    'faelligAm',
  );
  @override
  late final GeneratedColumn<DateTime> faelligAm = GeneratedColumn<DateTime>(
    'faellig_am',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _geplantFuerMeta = const VerificationMeta(
    'geplantFuer',
  );
  @override
  late final GeneratedColumn<DateTime> geplantFuer = GeneratedColumn<DateTime>(
    'geplant_fuer',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _erledigtAmMeta = const VerificationMeta(
    'erledigtAm',
  );
  @override
  late final GeneratedColumn<DateTime> erledigtAm = GeneratedColumn<DateTime>(
    'erledigt_am',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reihenfolgeMeta = const VerificationMeta(
    'reihenfolge',
  );
  @override
  late final GeneratedColumn<String> reihenfolge = GeneratedColumn<String>(
    'reihenfolge',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _geloeschtAmMeta = const VerificationMeta(
    'geloeschtAm',
  );
  @override
  late final GeneratedColumn<DateTime> geloeschtAm = GeneratedColumn<DateTime>(
    'geloescht_am',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projektId,
    elternId,
    titel,
    notiz,
    faelligAm,
    geplantFuer,
    erledigtAm,
    reihenfolge,
    geloeschtAm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'aufgaben';
  @override
  VerificationContext validateIntegrity(
    Insertable<AufgabeZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('projekt_id')) {
      context.handle(
        _projektIdMeta,
        projektId.isAcceptableOrUnknown(data['projekt_id']!, _projektIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projektIdMeta);
    }
    if (data.containsKey('eltern_id')) {
      context.handle(
        _elternIdMeta,
        elternId.isAcceptableOrUnknown(data['eltern_id']!, _elternIdMeta),
      );
    }
    if (data.containsKey('titel')) {
      context.handle(
        _titelMeta,
        titel.isAcceptableOrUnknown(data['titel']!, _titelMeta),
      );
    } else if (isInserting) {
      context.missing(_titelMeta);
    }
    if (data.containsKey('notiz')) {
      context.handle(
        _notizMeta,
        notiz.isAcceptableOrUnknown(data['notiz']!, _notizMeta),
      );
    }
    if (data.containsKey('faellig_am')) {
      context.handle(
        _faelligAmMeta,
        faelligAm.isAcceptableOrUnknown(data['faellig_am']!, _faelligAmMeta),
      );
    }
    if (data.containsKey('geplant_fuer')) {
      context.handle(
        _geplantFuerMeta,
        geplantFuer.isAcceptableOrUnknown(
          data['geplant_fuer']!,
          _geplantFuerMeta,
        ),
      );
    }
    if (data.containsKey('erledigt_am')) {
      context.handle(
        _erledigtAmMeta,
        erledigtAm.isAcceptableOrUnknown(data['erledigt_am']!, _erledigtAmMeta),
      );
    }
    if (data.containsKey('reihenfolge')) {
      context.handle(
        _reihenfolgeMeta,
        reihenfolge.isAcceptableOrUnknown(
          data['reihenfolge']!,
          _reihenfolgeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reihenfolgeMeta);
    }
    if (data.containsKey('geloescht_am')) {
      context.handle(
        _geloeschtAmMeta,
        geloeschtAm.isAcceptableOrUnknown(
          data['geloescht_am']!,
          _geloeschtAmMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AufgabeZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AufgabeZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projektId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}projekt_id'],
      )!,
      elternId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}eltern_id'],
      ),
      titel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titel'],
      )!,
      notiz: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notiz'],
      )!,
      faelligAm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}faellig_am'],
      ),
      geplantFuer: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}geplant_fuer'],
      ),
      erledigtAm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}erledigt_am'],
      ),
      reihenfolge: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reihenfolge'],
      )!,
      geloeschtAm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}geloescht_am'],
      ),
    );
  }

  @override
  $AufgabenTable createAlias(String alias) {
    return $AufgabenTable(attachedDatabase, alias);
  }
}

class AufgabeZeile extends DataClass implements Insertable<AufgabeZeile> {
  final String id;
  final String projektId;
  final String? elternId;
  final String titel;
  final String notiz;
  final DateTime? faelligAm;
  final DateTime? geplantFuer;
  final DateTime? erledigtAm;
  final String reihenfolge;
  final DateTime? geloeschtAm;
  const AufgabeZeile({
    required this.id,
    required this.projektId,
    this.elternId,
    required this.titel,
    required this.notiz,
    this.faelligAm,
    this.geplantFuer,
    this.erledigtAm,
    required this.reihenfolge,
    this.geloeschtAm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['projekt_id'] = Variable<String>(projektId);
    if (!nullToAbsent || elternId != null) {
      map['eltern_id'] = Variable<String>(elternId);
    }
    map['titel'] = Variable<String>(titel);
    map['notiz'] = Variable<String>(notiz);
    if (!nullToAbsent || faelligAm != null) {
      map['faellig_am'] = Variable<DateTime>(faelligAm);
    }
    if (!nullToAbsent || geplantFuer != null) {
      map['geplant_fuer'] = Variable<DateTime>(geplantFuer);
    }
    if (!nullToAbsent || erledigtAm != null) {
      map['erledigt_am'] = Variable<DateTime>(erledigtAm);
    }
    map['reihenfolge'] = Variable<String>(reihenfolge);
    if (!nullToAbsent || geloeschtAm != null) {
      map['geloescht_am'] = Variable<DateTime>(geloeschtAm);
    }
    return map;
  }

  AufgabenCompanion toCompanion(bool nullToAbsent) {
    return AufgabenCompanion(
      id: Value(id),
      projektId: Value(projektId),
      elternId: elternId == null && nullToAbsent
          ? const Value.absent()
          : Value(elternId),
      titel: Value(titel),
      notiz: Value(notiz),
      faelligAm: faelligAm == null && nullToAbsent
          ? const Value.absent()
          : Value(faelligAm),
      geplantFuer: geplantFuer == null && nullToAbsent
          ? const Value.absent()
          : Value(geplantFuer),
      erledigtAm: erledigtAm == null && nullToAbsent
          ? const Value.absent()
          : Value(erledigtAm),
      reihenfolge: Value(reihenfolge),
      geloeschtAm: geloeschtAm == null && nullToAbsent
          ? const Value.absent()
          : Value(geloeschtAm),
    );
  }

  factory AufgabeZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AufgabeZeile(
      id: serializer.fromJson<String>(json['id']),
      projektId: serializer.fromJson<String>(json['projektId']),
      elternId: serializer.fromJson<String?>(json['elternId']),
      titel: serializer.fromJson<String>(json['titel']),
      notiz: serializer.fromJson<String>(json['notiz']),
      faelligAm: serializer.fromJson<DateTime?>(json['faelligAm']),
      geplantFuer: serializer.fromJson<DateTime?>(json['geplantFuer']),
      erledigtAm: serializer.fromJson<DateTime?>(json['erledigtAm']),
      reihenfolge: serializer.fromJson<String>(json['reihenfolge']),
      geloeschtAm: serializer.fromJson<DateTime?>(json['geloeschtAm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projektId': serializer.toJson<String>(projektId),
      'elternId': serializer.toJson<String?>(elternId),
      'titel': serializer.toJson<String>(titel),
      'notiz': serializer.toJson<String>(notiz),
      'faelligAm': serializer.toJson<DateTime?>(faelligAm),
      'geplantFuer': serializer.toJson<DateTime?>(geplantFuer),
      'erledigtAm': serializer.toJson<DateTime?>(erledigtAm),
      'reihenfolge': serializer.toJson<String>(reihenfolge),
      'geloeschtAm': serializer.toJson<DateTime?>(geloeschtAm),
    };
  }

  AufgabeZeile copyWith({
    String? id,
    String? projektId,
    Value<String?> elternId = const Value.absent(),
    String? titel,
    String? notiz,
    Value<DateTime?> faelligAm = const Value.absent(),
    Value<DateTime?> geplantFuer = const Value.absent(),
    Value<DateTime?> erledigtAm = const Value.absent(),
    String? reihenfolge,
    Value<DateTime?> geloeschtAm = const Value.absent(),
  }) => AufgabeZeile(
    id: id ?? this.id,
    projektId: projektId ?? this.projektId,
    elternId: elternId.present ? elternId.value : this.elternId,
    titel: titel ?? this.titel,
    notiz: notiz ?? this.notiz,
    faelligAm: faelligAm.present ? faelligAm.value : this.faelligAm,
    geplantFuer: geplantFuer.present ? geplantFuer.value : this.geplantFuer,
    erledigtAm: erledigtAm.present ? erledigtAm.value : this.erledigtAm,
    reihenfolge: reihenfolge ?? this.reihenfolge,
    geloeschtAm: geloeschtAm.present ? geloeschtAm.value : this.geloeschtAm,
  );
  AufgabeZeile copyWithCompanion(AufgabenCompanion data) {
    return AufgabeZeile(
      id: data.id.present ? data.id.value : this.id,
      projektId: data.projektId.present ? data.projektId.value : this.projektId,
      elternId: data.elternId.present ? data.elternId.value : this.elternId,
      titel: data.titel.present ? data.titel.value : this.titel,
      notiz: data.notiz.present ? data.notiz.value : this.notiz,
      faelligAm: data.faelligAm.present ? data.faelligAm.value : this.faelligAm,
      geplantFuer: data.geplantFuer.present
          ? data.geplantFuer.value
          : this.geplantFuer,
      erledigtAm: data.erledigtAm.present
          ? data.erledigtAm.value
          : this.erledigtAm,
      reihenfolge: data.reihenfolge.present
          ? data.reihenfolge.value
          : this.reihenfolge,
      geloeschtAm: data.geloeschtAm.present
          ? data.geloeschtAm.value
          : this.geloeschtAm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AufgabeZeile(')
          ..write('id: $id, ')
          ..write('projektId: $projektId, ')
          ..write('elternId: $elternId, ')
          ..write('titel: $titel, ')
          ..write('notiz: $notiz, ')
          ..write('faelligAm: $faelligAm, ')
          ..write('geplantFuer: $geplantFuer, ')
          ..write('erledigtAm: $erledigtAm, ')
          ..write('reihenfolge: $reihenfolge, ')
          ..write('geloeschtAm: $geloeschtAm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    projektId,
    elternId,
    titel,
    notiz,
    faelligAm,
    geplantFuer,
    erledigtAm,
    reihenfolge,
    geloeschtAm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AufgabeZeile &&
          other.id == this.id &&
          other.projektId == this.projektId &&
          other.elternId == this.elternId &&
          other.titel == this.titel &&
          other.notiz == this.notiz &&
          other.faelligAm == this.faelligAm &&
          other.geplantFuer == this.geplantFuer &&
          other.erledigtAm == this.erledigtAm &&
          other.reihenfolge == this.reihenfolge &&
          other.geloeschtAm == this.geloeschtAm);
}

class AufgabenCompanion extends UpdateCompanion<AufgabeZeile> {
  final Value<String> id;
  final Value<String> projektId;
  final Value<String?> elternId;
  final Value<String> titel;
  final Value<String> notiz;
  final Value<DateTime?> faelligAm;
  final Value<DateTime?> geplantFuer;
  final Value<DateTime?> erledigtAm;
  final Value<String> reihenfolge;
  final Value<DateTime?> geloeschtAm;
  final Value<int> rowid;
  const AufgabenCompanion({
    this.id = const Value.absent(),
    this.projektId = const Value.absent(),
    this.elternId = const Value.absent(),
    this.titel = const Value.absent(),
    this.notiz = const Value.absent(),
    this.faelligAm = const Value.absent(),
    this.geplantFuer = const Value.absent(),
    this.erledigtAm = const Value.absent(),
    this.reihenfolge = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AufgabenCompanion.insert({
    required String id,
    required String projektId,
    this.elternId = const Value.absent(),
    required String titel,
    this.notiz = const Value.absent(),
    this.faelligAm = const Value.absent(),
    this.geplantFuer = const Value.absent(),
    this.erledigtAm = const Value.absent(),
    required String reihenfolge,
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projektId = Value(projektId),
       titel = Value(titel),
       reihenfolge = Value(reihenfolge);
  static Insertable<AufgabeZeile> custom({
    Expression<String>? id,
    Expression<String>? projektId,
    Expression<String>? elternId,
    Expression<String>? titel,
    Expression<String>? notiz,
    Expression<DateTime>? faelligAm,
    Expression<DateTime>? geplantFuer,
    Expression<DateTime>? erledigtAm,
    Expression<String>? reihenfolge,
    Expression<DateTime>? geloeschtAm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projektId != null) 'projekt_id': projektId,
      if (elternId != null) 'eltern_id': elternId,
      if (titel != null) 'titel': titel,
      if (notiz != null) 'notiz': notiz,
      if (faelligAm != null) 'faellig_am': faelligAm,
      if (geplantFuer != null) 'geplant_fuer': geplantFuer,
      if (erledigtAm != null) 'erledigt_am': erledigtAm,
      if (reihenfolge != null) 'reihenfolge': reihenfolge,
      if (geloeschtAm != null) 'geloescht_am': geloeschtAm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AufgabenCompanion copyWith({
    Value<String>? id,
    Value<String>? projektId,
    Value<String?>? elternId,
    Value<String>? titel,
    Value<String>? notiz,
    Value<DateTime?>? faelligAm,
    Value<DateTime?>? geplantFuer,
    Value<DateTime?>? erledigtAm,
    Value<String>? reihenfolge,
    Value<DateTime?>? geloeschtAm,
    Value<int>? rowid,
  }) {
    return AufgabenCompanion(
      id: id ?? this.id,
      projektId: projektId ?? this.projektId,
      elternId: elternId ?? this.elternId,
      titel: titel ?? this.titel,
      notiz: notiz ?? this.notiz,
      faelligAm: faelligAm ?? this.faelligAm,
      geplantFuer: geplantFuer ?? this.geplantFuer,
      erledigtAm: erledigtAm ?? this.erledigtAm,
      reihenfolge: reihenfolge ?? this.reihenfolge,
      geloeschtAm: geloeschtAm ?? this.geloeschtAm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projektId.present) {
      map['projekt_id'] = Variable<String>(projektId.value);
    }
    if (elternId.present) {
      map['eltern_id'] = Variable<String>(elternId.value);
    }
    if (titel.present) {
      map['titel'] = Variable<String>(titel.value);
    }
    if (notiz.present) {
      map['notiz'] = Variable<String>(notiz.value);
    }
    if (faelligAm.present) {
      map['faellig_am'] = Variable<DateTime>(faelligAm.value);
    }
    if (geplantFuer.present) {
      map['geplant_fuer'] = Variable<DateTime>(geplantFuer.value);
    }
    if (erledigtAm.present) {
      map['erledigt_am'] = Variable<DateTime>(erledigtAm.value);
    }
    if (reihenfolge.present) {
      map['reihenfolge'] = Variable<String>(reihenfolge.value);
    }
    if (geloeschtAm.present) {
      map['geloescht_am'] = Variable<DateTime>(geloeschtAm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AufgabenCompanion(')
          ..write('id: $id, ')
          ..write('projektId: $projektId, ')
          ..write('elternId: $elternId, ')
          ..write('titel: $titel, ')
          ..write('notiz: $notiz, ')
          ..write('faelligAm: $faelligAm, ')
          ..write('geplantFuer: $geplantFuer, ')
          ..write('erledigtAm: $erledigtAm, ')
          ..write('reihenfolge: $reihenfolge, ')
          ..write('geloeschtAm: $geloeschtAm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KalenderRegelnTable extends KalenderRegeln
    with TableInfo<$KalenderRegelnTable, KalenderRegelZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KalenderRegelnTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projektIdMeta = const VerificationMeta(
    'projektId',
  );
  @override
  late final GeneratedColumn<String> projektId = GeneratedColumn<String>(
    'projekt_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kalenderMeta = const VerificationMeta(
    'kalender',
  );
  @override
  late final GeneratedColumn<String> kalender = GeneratedColumn<String>(
    'kalender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> stichworte =
      GeneratedColumn<String>(
        'stichworte',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<String>>($KalenderRegelnTable.$converterstichworte);
  static const VerificationMeta _geloeschtAmMeta = const VerificationMeta(
    'geloeschtAm',
  );
  @override
  late final GeneratedColumn<DateTime> geloeschtAm = GeneratedColumn<DateTime>(
    'geloescht_am',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projektId,
    kalender,
    stichworte,
    geloeschtAm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kalender_regeln';
  @override
  VerificationContext validateIntegrity(
    Insertable<KalenderRegelZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('projekt_id')) {
      context.handle(
        _projektIdMeta,
        projektId.isAcceptableOrUnknown(data['projekt_id']!, _projektIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projektIdMeta);
    }
    if (data.containsKey('kalender')) {
      context.handle(
        _kalenderMeta,
        kalender.isAcceptableOrUnknown(data['kalender']!, _kalenderMeta),
      );
    }
    if (data.containsKey('geloescht_am')) {
      context.handle(
        _geloeschtAmMeta,
        geloeschtAm.isAcceptableOrUnknown(
          data['geloescht_am']!,
          _geloeschtAmMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KalenderRegelZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KalenderRegelZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projektId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}projekt_id'],
      )!,
      kalender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kalender'],
      ),
      stichworte: $KalenderRegelnTable.$converterstichworte.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}stichworte'],
        )!,
      ),
      geloeschtAm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}geloescht_am'],
      ),
    );
  }

  @override
  $KalenderRegelnTable createAlias(String alias) {
    return $KalenderRegelnTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterstichworte =
      const ListeAlsJson();
}

class KalenderRegelZeile extends DataClass
    implements Insertable<KalenderRegelZeile> {
  final String id;
  final String projektId;
  final String? kalender;
  final List<String> stichworte;
  final DateTime? geloeschtAm;
  const KalenderRegelZeile({
    required this.id,
    required this.projektId,
    this.kalender,
    required this.stichworte,
    this.geloeschtAm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['projekt_id'] = Variable<String>(projektId);
    if (!nullToAbsent || kalender != null) {
      map['kalender'] = Variable<String>(kalender);
    }
    {
      map['stichworte'] = Variable<String>(
        $KalenderRegelnTable.$converterstichworte.toSql(stichworte),
      );
    }
    if (!nullToAbsent || geloeschtAm != null) {
      map['geloescht_am'] = Variable<DateTime>(geloeschtAm);
    }
    return map;
  }

  KalenderRegelnCompanion toCompanion(bool nullToAbsent) {
    return KalenderRegelnCompanion(
      id: Value(id),
      projektId: Value(projektId),
      kalender: kalender == null && nullToAbsent
          ? const Value.absent()
          : Value(kalender),
      stichworte: Value(stichworte),
      geloeschtAm: geloeschtAm == null && nullToAbsent
          ? const Value.absent()
          : Value(geloeschtAm),
    );
  }

  factory KalenderRegelZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KalenderRegelZeile(
      id: serializer.fromJson<String>(json['id']),
      projektId: serializer.fromJson<String>(json['projektId']),
      kalender: serializer.fromJson<String?>(json['kalender']),
      stichworte: serializer.fromJson<List<String>>(json['stichworte']),
      geloeschtAm: serializer.fromJson<DateTime?>(json['geloeschtAm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projektId': serializer.toJson<String>(projektId),
      'kalender': serializer.toJson<String?>(kalender),
      'stichworte': serializer.toJson<List<String>>(stichworte),
      'geloeschtAm': serializer.toJson<DateTime?>(geloeschtAm),
    };
  }

  KalenderRegelZeile copyWith({
    String? id,
    String? projektId,
    Value<String?> kalender = const Value.absent(),
    List<String>? stichworte,
    Value<DateTime?> geloeschtAm = const Value.absent(),
  }) => KalenderRegelZeile(
    id: id ?? this.id,
    projektId: projektId ?? this.projektId,
    kalender: kalender.present ? kalender.value : this.kalender,
    stichworte: stichworte ?? this.stichworte,
    geloeschtAm: geloeschtAm.present ? geloeschtAm.value : this.geloeschtAm,
  );
  KalenderRegelZeile copyWithCompanion(KalenderRegelnCompanion data) {
    return KalenderRegelZeile(
      id: data.id.present ? data.id.value : this.id,
      projektId: data.projektId.present ? data.projektId.value : this.projektId,
      kalender: data.kalender.present ? data.kalender.value : this.kalender,
      stichworte: data.stichworte.present
          ? data.stichworte.value
          : this.stichworte,
      geloeschtAm: data.geloeschtAm.present
          ? data.geloeschtAm.value
          : this.geloeschtAm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KalenderRegelZeile(')
          ..write('id: $id, ')
          ..write('projektId: $projektId, ')
          ..write('kalender: $kalender, ')
          ..write('stichworte: $stichworte, ')
          ..write('geloeschtAm: $geloeschtAm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, projektId, kalender, stichworte, geloeschtAm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KalenderRegelZeile &&
          other.id == this.id &&
          other.projektId == this.projektId &&
          other.kalender == this.kalender &&
          other.stichworte == this.stichworte &&
          other.geloeschtAm == this.geloeschtAm);
}

class KalenderRegelnCompanion extends UpdateCompanion<KalenderRegelZeile> {
  final Value<String> id;
  final Value<String> projektId;
  final Value<String?> kalender;
  final Value<List<String>> stichworte;
  final Value<DateTime?> geloeschtAm;
  final Value<int> rowid;
  const KalenderRegelnCompanion({
    this.id = const Value.absent(),
    this.projektId = const Value.absent(),
    this.kalender = const Value.absent(),
    this.stichworte = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KalenderRegelnCompanion.insert({
    required String id,
    required String projektId,
    this.kalender = const Value.absent(),
    this.stichworte = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projektId = Value(projektId);
  static Insertable<KalenderRegelZeile> custom({
    Expression<String>? id,
    Expression<String>? projektId,
    Expression<String>? kalender,
    Expression<String>? stichworte,
    Expression<DateTime>? geloeschtAm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projektId != null) 'projekt_id': projektId,
      if (kalender != null) 'kalender': kalender,
      if (stichworte != null) 'stichworte': stichworte,
      if (geloeschtAm != null) 'geloescht_am': geloeschtAm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KalenderRegelnCompanion copyWith({
    Value<String>? id,
    Value<String>? projektId,
    Value<String?>? kalender,
    Value<List<String>>? stichworte,
    Value<DateTime?>? geloeschtAm,
    Value<int>? rowid,
  }) {
    return KalenderRegelnCompanion(
      id: id ?? this.id,
      projektId: projektId ?? this.projektId,
      kalender: kalender ?? this.kalender,
      stichworte: stichworte ?? this.stichworte,
      geloeschtAm: geloeschtAm ?? this.geloeschtAm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projektId.present) {
      map['projekt_id'] = Variable<String>(projektId.value);
    }
    if (kalender.present) {
      map['kalender'] = Variable<String>(kalender.value);
    }
    if (stichworte.present) {
      map['stichworte'] = Variable<String>(
        $KalenderRegelnTable.$converterstichworte.toSql(stichworte.value),
      );
    }
    if (geloeschtAm.present) {
      map['geloescht_am'] = Variable<DateTime>(geloeschtAm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KalenderRegelnCompanion(')
          ..write('id: $id, ')
          ..write('projektId: $projektId, ')
          ..write('kalender: $kalender, ')
          ..write('stichworte: $stichworte, ')
          ..write('geloeschtAm: $geloeschtAm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ErryDatenbank extends GeneratedDatabase {
  _$ErryDatenbank(QueryExecutor e) : super(e);
  $ErryDatenbankManager get managers => $ErryDatenbankManager(this);
  late final $BereicheTable bereiche = $BereicheTable(this);
  late final $ProjekteTable projekte = $ProjekteTable(this);
  late final $SeitenTable seiten = $SeitenTable(this);
  late final $AufgabenTable aufgaben = $AufgabenTable(this);
  late final $KalenderRegelnTable kalenderRegeln = $KalenderRegelnTable(this);
  late final Index projekteBereich = Index(
    'projekte_bereich',
    'CREATE INDEX projekte_bereich ON projekte (bereich_id)',
  );
  late final Index seitenProjekt = Index(
    'seiten_projekt',
    'CREATE INDEX seiten_projekt ON seiten (projekt_id)',
  );
  late final Index aufgabenProjekt = Index(
    'aufgaben_projekt',
    'CREATE INDEX aufgaben_projekt ON aufgaben (projekt_id)',
  );
  late final Index aufgabenFaellig = Index(
    'aufgaben_faellig',
    'CREATE INDEX aufgaben_faellig ON aufgaben (faellig_am)',
  );
  late final Index aufgabenGeplant = Index(
    'aufgaben_geplant',
    'CREATE INDEX aufgaben_geplant ON aufgaben (geplant_fuer)',
  );
  late final Index regelnProjekt = Index(
    'regeln_projekt',
    'CREATE INDEX regeln_projekt ON kalender_regeln (projekt_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    bereiche,
    projekte,
    seiten,
    aufgaben,
    kalenderRegeln,
    projekteBereich,
    seitenProjekt,
    aufgabenProjekt,
    aufgabenFaellig,
    aufgabenGeplant,
    regelnProjekt,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$BereicheTableCreateCompanionBuilder = BereicheCompanion Function({
  required String id,
  required String name,
  required String reihenfolge,
  Value<DateTime?> geloeschtAm,
  Value<int> rowid,
});
typedef $$BereicheTableUpdateCompanionBuilder = BereicheCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> reihenfolge,
  Value<DateTime?> geloeschtAm,
  Value<int> rowid,
});

class $$BereicheTableFilterComposer
    extends Composer<_$ErryDatenbank, $BereicheTable> {
  $$BereicheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reihenfolge => $composableBuilder(
    column: $table.reihenfolge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BereicheTableOrderingComposer
    extends Composer<_$ErryDatenbank, $BereicheTable> {
  $$BereicheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reihenfolge => $composableBuilder(
    column: $table.reihenfolge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BereicheTableAnnotationComposer
    extends Composer<_$ErryDatenbank, $BereicheTable> {
  $$BereicheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get reihenfolge => $composableBuilder(
    column: $table.reihenfolge,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => column,
  );
}

class $$BereicheTableTableManager
    extends
        RootTableManager<
          _$ErryDatenbank,
          $BereicheTable,
          BereichZeile,
          $$BereicheTableFilterComposer,
          $$BereicheTableOrderingComposer,
          $$BereicheTableAnnotationComposer,
          $$BereicheTableCreateCompanionBuilder,
          $$BereicheTableUpdateCompanionBuilder,
          (
            BereichZeile,
            BaseReferences<_$ErryDatenbank, $BereicheTable, BereichZeile>,
          ),
          BereichZeile,
          PrefetchHooks Function()
        > {
  $$BereicheTableTableManager(_$ErryDatenbank db, $BereicheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BereicheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BereicheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BereicheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> reihenfolge = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BereicheCompanion(
                id: id,
                name: name,
                reihenfolge: reihenfolge,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String reihenfolge,
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BereicheCompanion.insert(
                id: id,
                name: name,
                reihenfolge: reihenfolge,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BereicheTable, BereichZeile>(table),
                  BaseReferences<_$ErryDatenbank, $BereicheTable, BereichZeile>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BereicheTableProcessedTableManager =
    ProcessedTableManager<
      _$ErryDatenbank,
      $BereicheTable,
      BereichZeile,
      $$BereicheTableFilterComposer,
      $$BereicheTableOrderingComposer,
      $$BereicheTableAnnotationComposer,
      $$BereicheTableCreateCompanionBuilder,
      $$BereicheTableUpdateCompanionBuilder,
      (
        BereichZeile,
        BaseReferences<_$ErryDatenbank, $BereicheTable, BereichZeile>,
      ),
      BereichZeile,
      PrefetchHooks Function()
    >;
typedef $$ProjekteTableCreateCompanionBuilder = ProjekteCompanion Function({
  required String id,
  required String bereichId,
  required String name,
  required int farbe,
  required String reihenfolge,
  Value<DateTime?> zieldatum,
  Value<DateTime?> geloeschtAm,
  Value<int> rowid,
});
typedef $$ProjekteTableUpdateCompanionBuilder = ProjekteCompanion Function({
  Value<String> id,
  Value<String> bereichId,
  Value<String> name,
  Value<int> farbe,
  Value<String> reihenfolge,
  Value<DateTime?> zieldatum,
  Value<DateTime?> geloeschtAm,
  Value<int> rowid,
});

class $$ProjekteTableFilterComposer
    extends Composer<_$ErryDatenbank, $ProjekteTable> {
  $$ProjekteTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bereichId => $composableBuilder(
    column: $table.bereichId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get farbe => $composableBuilder(
    column: $table.farbe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reihenfolge => $composableBuilder(
    column: $table.reihenfolge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get zieldatum => $composableBuilder(
    column: $table.zieldatum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProjekteTableOrderingComposer
    extends Composer<_$ErryDatenbank, $ProjekteTable> {
  $$ProjekteTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bereichId => $composableBuilder(
    column: $table.bereichId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get farbe => $composableBuilder(
    column: $table.farbe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reihenfolge => $composableBuilder(
    column: $table.reihenfolge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get zieldatum => $composableBuilder(
    column: $table.zieldatum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjekteTableAnnotationComposer
    extends Composer<_$ErryDatenbank, $ProjekteTable> {
  $$ProjekteTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bereichId =>
      $composableBuilder(column: $table.bereichId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get farbe =>
      $composableBuilder(column: $table.farbe, builder: (column) => column);

  GeneratedColumn<String> get reihenfolge => $composableBuilder(
    column: $table.reihenfolge,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get zieldatum =>
      $composableBuilder(column: $table.zieldatum, builder: (column) => column);

  GeneratedColumn<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => column,
  );
}

class $$ProjekteTableTableManager
    extends
        RootTableManager<
          _$ErryDatenbank,
          $ProjekteTable,
          ProjektZeile,
          $$ProjekteTableFilterComposer,
          $$ProjekteTableOrderingComposer,
          $$ProjekteTableAnnotationComposer,
          $$ProjekteTableCreateCompanionBuilder,
          $$ProjekteTableUpdateCompanionBuilder,
          (
            ProjektZeile,
            BaseReferences<_$ErryDatenbank, $ProjekteTable, ProjektZeile>,
          ),
          ProjektZeile,
          PrefetchHooks Function()
        > {
  $$ProjekteTableTableManager(_$ErryDatenbank db, $ProjekteTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjekteTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjekteTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjekteTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> bereichId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> farbe = const Value.absent(),
                Value<String> reihenfolge = const Value.absent(),
                Value<DateTime?> zieldatum = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjekteCompanion(
                id: id,
                bereichId: bereichId,
                name: name,
                farbe: farbe,
                reihenfolge: reihenfolge,
                zieldatum: zieldatum,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String bereichId,
                required String name,
                required int farbe,
                required String reihenfolge,
                Value<DateTime?> zieldatum = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjekteCompanion.insert(
                id: id,
                bereichId: bereichId,
                name: name,
                farbe: farbe,
                reihenfolge: reihenfolge,
                zieldatum: zieldatum,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProjekteTable, ProjektZeile>(table),
                  BaseReferences<_$ErryDatenbank, $ProjekteTable, ProjektZeile>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProjekteTableProcessedTableManager =
    ProcessedTableManager<
      _$ErryDatenbank,
      $ProjekteTable,
      ProjektZeile,
      $$ProjekteTableFilterComposer,
      $$ProjekteTableOrderingComposer,
      $$ProjekteTableAnnotationComposer,
      $$ProjekteTableCreateCompanionBuilder,
      $$ProjekteTableUpdateCompanionBuilder,
      (
        ProjektZeile,
        BaseReferences<_$ErryDatenbank, $ProjekteTable, ProjektZeile>,
      ),
      ProjektZeile,
      PrefetchHooks Function()
    >;
typedef $$SeitenTableCreateCompanionBuilder = SeitenCompanion Function({
  required String id,
  required String projektId,
  required SeitenArt art,
  required String titel,
  required String reihenfolge,
  Value<DateTime?> geloeschtAm,
  Value<int> rowid,
});
typedef $$SeitenTableUpdateCompanionBuilder = SeitenCompanion Function({
  Value<String> id,
  Value<String> projektId,
  Value<SeitenArt> art,
  Value<String> titel,
  Value<String> reihenfolge,
  Value<DateTime?> geloeschtAm,
  Value<int> rowid,
});

class $$SeitenTableFilterComposer
    extends Composer<_$ErryDatenbank, $SeitenTable> {
  $$SeitenTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projektId => $composableBuilder(
    column: $table.projektId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SeitenArt, SeitenArt, String> get art =>
      $composableBuilder(
        column: $table.art,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get titel => $composableBuilder(
    column: $table.titel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reihenfolge => $composableBuilder(
    column: $table.reihenfolge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SeitenTableOrderingComposer
    extends Composer<_$ErryDatenbank, $SeitenTable> {
  $$SeitenTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projektId => $composableBuilder(
    column: $table.projektId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get art => $composableBuilder(
    column: $table.art,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titel => $composableBuilder(
    column: $table.titel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reihenfolge => $composableBuilder(
    column: $table.reihenfolge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SeitenTableAnnotationComposer
    extends Composer<_$ErryDatenbank, $SeitenTable> {
  $$SeitenTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projektId =>
      $composableBuilder(column: $table.projektId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SeitenArt, String> get art =>
      $composableBuilder(column: $table.art, builder: (column) => column);

  GeneratedColumn<String> get titel =>
      $composableBuilder(column: $table.titel, builder: (column) => column);

  GeneratedColumn<String> get reihenfolge => $composableBuilder(
    column: $table.reihenfolge,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => column,
  );
}

class $$SeitenTableTableManager
    extends
        RootTableManager<
          _$ErryDatenbank,
          $SeitenTable,
          SeiteZeile,
          $$SeitenTableFilterComposer,
          $$SeitenTableOrderingComposer,
          $$SeitenTableAnnotationComposer,
          $$SeitenTableCreateCompanionBuilder,
          $$SeitenTableUpdateCompanionBuilder,
          (
            SeiteZeile,
            BaseReferences<_$ErryDatenbank, $SeitenTable, SeiteZeile>,
          ),
          SeiteZeile,
          PrefetchHooks Function()
        > {
  $$SeitenTableTableManager(_$ErryDatenbank db, $SeitenTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeitenTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeitenTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeitenTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projektId = const Value.absent(),
                Value<SeitenArt> art = const Value.absent(),
                Value<String> titel = const Value.absent(),
                Value<String> reihenfolge = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeitenCompanion(
                id: id,
                projektId: projektId,
                art: art,
                titel: titel,
                reihenfolge: reihenfolge,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projektId,
                required SeitenArt art,
                required String titel,
                required String reihenfolge,
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeitenCompanion.insert(
                id: id,
                projektId: projektId,
                art: art,
                titel: titel,
                reihenfolge: reihenfolge,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SeitenTable, SeiteZeile>(table),
                  BaseReferences<_$ErryDatenbank, $SeitenTable, SeiteZeile>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SeitenTableProcessedTableManager =
    ProcessedTableManager<
      _$ErryDatenbank,
      $SeitenTable,
      SeiteZeile,
      $$SeitenTableFilterComposer,
      $$SeitenTableOrderingComposer,
      $$SeitenTableAnnotationComposer,
      $$SeitenTableCreateCompanionBuilder,
      $$SeitenTableUpdateCompanionBuilder,
      (SeiteZeile, BaseReferences<_$ErryDatenbank, $SeitenTable, SeiteZeile>),
      SeiteZeile,
      PrefetchHooks Function()
    >;
typedef $$AufgabenTableCreateCompanionBuilder = AufgabenCompanion Function({
  required String id,
  required String projektId,
  Value<String?> elternId,
  required String titel,
  Value<String> notiz,
  Value<DateTime?> faelligAm,
  Value<DateTime?> geplantFuer,
  Value<DateTime?> erledigtAm,
  required String reihenfolge,
  Value<DateTime?> geloeschtAm,
  Value<int> rowid,
});
typedef $$AufgabenTableUpdateCompanionBuilder = AufgabenCompanion Function({
  Value<String> id,
  Value<String> projektId,
  Value<String?> elternId,
  Value<String> titel,
  Value<String> notiz,
  Value<DateTime?> faelligAm,
  Value<DateTime?> geplantFuer,
  Value<DateTime?> erledigtAm,
  Value<String> reihenfolge,
  Value<DateTime?> geloeschtAm,
  Value<int> rowid,
});

class $$AufgabenTableFilterComposer
    extends Composer<_$ErryDatenbank, $AufgabenTable> {
  $$AufgabenTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projektId => $composableBuilder(
    column: $table.projektId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get elternId => $composableBuilder(
    column: $table.elternId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titel => $composableBuilder(
    column: $table.titel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notiz => $composableBuilder(
    column: $table.notiz,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get faelligAm => $composableBuilder(
    column: $table.faelligAm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get geplantFuer => $composableBuilder(
    column: $table.geplantFuer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get erledigtAm => $composableBuilder(
    column: $table.erledigtAm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reihenfolge => $composableBuilder(
    column: $table.reihenfolge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AufgabenTableOrderingComposer
    extends Composer<_$ErryDatenbank, $AufgabenTable> {
  $$AufgabenTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projektId => $composableBuilder(
    column: $table.projektId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get elternId => $composableBuilder(
    column: $table.elternId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titel => $composableBuilder(
    column: $table.titel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notiz => $composableBuilder(
    column: $table.notiz,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get faelligAm => $composableBuilder(
    column: $table.faelligAm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get geplantFuer => $composableBuilder(
    column: $table.geplantFuer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get erledigtAm => $composableBuilder(
    column: $table.erledigtAm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reihenfolge => $composableBuilder(
    column: $table.reihenfolge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AufgabenTableAnnotationComposer
    extends Composer<_$ErryDatenbank, $AufgabenTable> {
  $$AufgabenTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projektId =>
      $composableBuilder(column: $table.projektId, builder: (column) => column);

  GeneratedColumn<String> get elternId =>
      $composableBuilder(column: $table.elternId, builder: (column) => column);

  GeneratedColumn<String> get titel =>
      $composableBuilder(column: $table.titel, builder: (column) => column);

  GeneratedColumn<String> get notiz =>
      $composableBuilder(column: $table.notiz, builder: (column) => column);

  GeneratedColumn<DateTime> get faelligAm =>
      $composableBuilder(column: $table.faelligAm, builder: (column) => column);

  GeneratedColumn<DateTime> get geplantFuer => $composableBuilder(
    column: $table.geplantFuer,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get erledigtAm => $composableBuilder(
    column: $table.erledigtAm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reihenfolge => $composableBuilder(
    column: $table.reihenfolge,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => column,
  );
}

class $$AufgabenTableTableManager
    extends
        RootTableManager<
          _$ErryDatenbank,
          $AufgabenTable,
          AufgabeZeile,
          $$AufgabenTableFilterComposer,
          $$AufgabenTableOrderingComposer,
          $$AufgabenTableAnnotationComposer,
          $$AufgabenTableCreateCompanionBuilder,
          $$AufgabenTableUpdateCompanionBuilder,
          (
            AufgabeZeile,
            BaseReferences<_$ErryDatenbank, $AufgabenTable, AufgabeZeile>,
          ),
          AufgabeZeile,
          PrefetchHooks Function()
        > {
  $$AufgabenTableTableManager(_$ErryDatenbank db, $AufgabenTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AufgabenTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AufgabenTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AufgabenTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projektId = const Value.absent(),
                Value<String?> elternId = const Value.absent(),
                Value<String> titel = const Value.absent(),
                Value<String> notiz = const Value.absent(),
                Value<DateTime?> faelligAm = const Value.absent(),
                Value<DateTime?> geplantFuer = const Value.absent(),
                Value<DateTime?> erledigtAm = const Value.absent(),
                Value<String> reihenfolge = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AufgabenCompanion(
                id: id,
                projektId: projektId,
                elternId: elternId,
                titel: titel,
                notiz: notiz,
                faelligAm: faelligAm,
                geplantFuer: geplantFuer,
                erledigtAm: erledigtAm,
                reihenfolge: reihenfolge,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projektId,
                Value<String?> elternId = const Value.absent(),
                required String titel,
                Value<String> notiz = const Value.absent(),
                Value<DateTime?> faelligAm = const Value.absent(),
                Value<DateTime?> geplantFuer = const Value.absent(),
                Value<DateTime?> erledigtAm = const Value.absent(),
                required String reihenfolge,
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AufgabenCompanion.insert(
                id: id,
                projektId: projektId,
                elternId: elternId,
                titel: titel,
                notiz: notiz,
                faelligAm: faelligAm,
                geplantFuer: geplantFuer,
                erledigtAm: erledigtAm,
                reihenfolge: reihenfolge,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AufgabenTable, AufgabeZeile>(table),
                  BaseReferences<_$ErryDatenbank, $AufgabenTable, AufgabeZeile>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AufgabenTableProcessedTableManager =
    ProcessedTableManager<
      _$ErryDatenbank,
      $AufgabenTable,
      AufgabeZeile,
      $$AufgabenTableFilterComposer,
      $$AufgabenTableOrderingComposer,
      $$AufgabenTableAnnotationComposer,
      $$AufgabenTableCreateCompanionBuilder,
      $$AufgabenTableUpdateCompanionBuilder,
      (
        AufgabeZeile,
        BaseReferences<_$ErryDatenbank, $AufgabenTable, AufgabeZeile>,
      ),
      AufgabeZeile,
      PrefetchHooks Function()
    >;
typedef $$KalenderRegelnTableCreateCompanionBuilder =
    KalenderRegelnCompanion Function({
      required String id,
      required String projektId,
      Value<String?> kalender,
      Value<List<String>> stichworte,
      Value<DateTime?> geloeschtAm,
      Value<int> rowid,
    });
typedef $$KalenderRegelnTableUpdateCompanionBuilder =
    KalenderRegelnCompanion Function({
      Value<String> id,
      Value<String> projektId,
      Value<String?> kalender,
      Value<List<String>> stichworte,
      Value<DateTime?> geloeschtAm,
      Value<int> rowid,
    });

class $$KalenderRegelnTableFilterComposer
    extends Composer<_$ErryDatenbank, $KalenderRegelnTable> {
  $$KalenderRegelnTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projektId => $composableBuilder(
    column: $table.projektId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kalender => $composableBuilder(
    column: $table.kalender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get stichworte => $composableBuilder(
    column: $table.stichworte,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KalenderRegelnTableOrderingComposer
    extends Composer<_$ErryDatenbank, $KalenderRegelnTable> {
  $$KalenderRegelnTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projektId => $composableBuilder(
    column: $table.projektId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kalender => $composableBuilder(
    column: $table.kalender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stichworte => $composableBuilder(
    column: $table.stichworte,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KalenderRegelnTableAnnotationComposer
    extends Composer<_$ErryDatenbank, $KalenderRegelnTable> {
  $$KalenderRegelnTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get projektId =>
      $composableBuilder(column: $table.projektId, builder: (column) => column);

  GeneratedColumn<String> get kalender =>
      $composableBuilder(column: $table.kalender, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get stichworte =>
      $composableBuilder(
        column: $table.stichworte,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => column,
  );
}

class $$KalenderRegelnTableTableManager
    extends
        RootTableManager<
          _$ErryDatenbank,
          $KalenderRegelnTable,
          KalenderRegelZeile,
          $$KalenderRegelnTableFilterComposer,
          $$KalenderRegelnTableOrderingComposer,
          $$KalenderRegelnTableAnnotationComposer,
          $$KalenderRegelnTableCreateCompanionBuilder,
          $$KalenderRegelnTableUpdateCompanionBuilder,
          (
            KalenderRegelZeile,
            BaseReferences<
              _$ErryDatenbank,
              $KalenderRegelnTable,
              KalenderRegelZeile
            >,
          ),
          KalenderRegelZeile,
          PrefetchHooks Function()
        > {
  $$KalenderRegelnTableTableManager(
    _$ErryDatenbank db,
    $KalenderRegelnTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KalenderRegelnTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KalenderRegelnTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KalenderRegelnTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projektId = const Value.absent(),
                Value<String?> kalender = const Value.absent(),
                Value<List<String>> stichworte = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KalenderRegelnCompanion(
                id: id,
                projektId: projektId,
                kalender: kalender,
                stichworte: stichworte,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projektId,
                Value<String?> kalender = const Value.absent(),
                Value<List<String>> stichworte = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KalenderRegelnCompanion.insert(
                id: id,
                projektId: projektId,
                kalender: kalender,
                stichworte: stichworte,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KalenderRegelnTable, KalenderRegelZeile>(table),
                  BaseReferences<
                    _$ErryDatenbank,
                    $KalenderRegelnTable,
                    KalenderRegelZeile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KalenderRegelnTableProcessedTableManager =
    ProcessedTableManager<
      _$ErryDatenbank,
      $KalenderRegelnTable,
      KalenderRegelZeile,
      $$KalenderRegelnTableFilterComposer,
      $$KalenderRegelnTableOrderingComposer,
      $$KalenderRegelnTableAnnotationComposer,
      $$KalenderRegelnTableCreateCompanionBuilder,
      $$KalenderRegelnTableUpdateCompanionBuilder,
      (
        KalenderRegelZeile,
        BaseReferences<
          _$ErryDatenbank,
          $KalenderRegelnTable,
          KalenderRegelZeile
        >,
      ),
      KalenderRegelZeile,
      PrefetchHooks Function()
    >;

class $ErryDatenbankManager {
  final _$ErryDatenbank _db;
  $ErryDatenbankManager(this._db);
  $$BereicheTableTableManager get bereiche =>
      $$BereicheTableTableManager(_db, _db.bereiche);
  $$ProjekteTableTableManager get projekte =>
      $$ProjekteTableTableManager(_db, _db.projekte);
  $$SeitenTableTableManager get seiten =>
      $$SeitenTableTableManager(_db, _db.seiten);
  $$AufgabenTableTableManager get aufgaben =>
      $$AufgabenTableTableManager(_db, _db.aufgaben);
  $$KalenderRegelnTableTableManager get kalenderRegeln =>
      $$KalenderRegelnTableTableManager(_db, _db.kalenderRegeln);
}
