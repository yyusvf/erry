// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'datenbank.dart';

// ignore_for_file: type=lint
class Suchindex extends Table
    with
        TableInfo<Suchindex, SuchindexData>,
        VirtualTableInfo<Suchindex, SuchindexData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Suchindex(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _artMeta = const VerificationMeta('art');
  late final GeneratedColumn<String> art = GeneratedColumn<String>(
    'art',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _eintragMeta = const VerificationMeta(
    'eintrag',
  );
  late final GeneratedColumn<String> eintrag = GeneratedColumn<String>(
    'eintrag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _projektMeta = const VerificationMeta(
    'projekt',
  );
  late final GeneratedColumn<String> projekt = GeneratedColumn<String>(
    'projekt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _titelMeta = const VerificationMeta('titel');
  late final GeneratedColumn<String> titel = GeneratedColumn<String>(
    'titel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _inhaltMeta = const VerificationMeta('inhalt');
  late final GeneratedColumn<String> inhalt = GeneratedColumn<String>(
    'inhalt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [art, eintrag, projekt, titel, inhalt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'suchindex';
  @override
  VerificationContext validateIntegrity(
    Insertable<SuchindexData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('art')) {
      context.handle(
        _artMeta,
        art.isAcceptableOrUnknown(data['art']!, _artMeta),
      );
    } else if (isInserting) {
      context.missing(_artMeta);
    }
    if (data.containsKey('eintrag')) {
      context.handle(
        _eintragMeta,
        eintrag.isAcceptableOrUnknown(data['eintrag']!, _eintragMeta),
      );
    } else if (isInserting) {
      context.missing(_eintragMeta);
    }
    if (data.containsKey('projekt')) {
      context.handle(
        _projektMeta,
        projekt.isAcceptableOrUnknown(data['projekt']!, _projektMeta),
      );
    } else if (isInserting) {
      context.missing(_projektMeta);
    }
    if (data.containsKey('titel')) {
      context.handle(
        _titelMeta,
        titel.isAcceptableOrUnknown(data['titel']!, _titelMeta),
      );
    } else if (isInserting) {
      context.missing(_titelMeta);
    }
    if (data.containsKey('inhalt')) {
      context.handle(
        _inhaltMeta,
        inhalt.isAcceptableOrUnknown(data['inhalt']!, _inhaltMeta),
      );
    } else if (isInserting) {
      context.missing(_inhaltMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  SuchindexData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SuchindexData(
      art: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}art'],
      )!,
      eintrag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}eintrag'],
      )!,
      projekt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}projekt'],
      )!,
      titel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titel'],
      )!,
      inhalt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inhalt'],
      )!,
    );
  }

  @override
  Suchindex createAlias(String alias) {
    return Suchindex(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
  @override
  String get moduleAndArgs =>
      'fts5(art UNINDEXED, eintrag UNINDEXED, projekt UNINDEXED, titel, inhalt, tokenize = \'unicode61 remove_diacritics 2\')';
}

class SuchindexData extends DataClass implements Insertable<SuchindexData> {
  final String art;
  final String eintrag;
  final String projekt;
  final String titel;
  final String inhalt;
  const SuchindexData({
    required this.art,
    required this.eintrag,
    required this.projekt,
    required this.titel,
    required this.inhalt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['art'] = Variable<String>(art);
    map['eintrag'] = Variable<String>(eintrag);
    map['projekt'] = Variable<String>(projekt);
    map['titel'] = Variable<String>(titel);
    map['inhalt'] = Variable<String>(inhalt);
    return map;
  }

  SuchindexCompanion toCompanion(bool nullToAbsent) {
    return SuchindexCompanion(
      art: Value(art),
      eintrag: Value(eintrag),
      projekt: Value(projekt),
      titel: Value(titel),
      inhalt: Value(inhalt),
    );
  }

  factory SuchindexData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SuchindexData(
      art: serializer.fromJson<String>(json['art']),
      eintrag: serializer.fromJson<String>(json['eintrag']),
      projekt: serializer.fromJson<String>(json['projekt']),
      titel: serializer.fromJson<String>(json['titel']),
      inhalt: serializer.fromJson<String>(json['inhalt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'art': serializer.toJson<String>(art),
      'eintrag': serializer.toJson<String>(eintrag),
      'projekt': serializer.toJson<String>(projekt),
      'titel': serializer.toJson<String>(titel),
      'inhalt': serializer.toJson<String>(inhalt),
    };
  }

  SuchindexData copyWith({
    String? art,
    String? eintrag,
    String? projekt,
    String? titel,
    String? inhalt,
  }) => SuchindexData(
    art: art ?? this.art,
    eintrag: eintrag ?? this.eintrag,
    projekt: projekt ?? this.projekt,
    titel: titel ?? this.titel,
    inhalt: inhalt ?? this.inhalt,
  );
  SuchindexData copyWithCompanion(SuchindexCompanion data) {
    return SuchindexData(
      art: data.art.present ? data.art.value : this.art,
      eintrag: data.eintrag.present ? data.eintrag.value : this.eintrag,
      projekt: data.projekt.present ? data.projekt.value : this.projekt,
      titel: data.titel.present ? data.titel.value : this.titel,
      inhalt: data.inhalt.present ? data.inhalt.value : this.inhalt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SuchindexData(')
          ..write('art: $art, ')
          ..write('eintrag: $eintrag, ')
          ..write('projekt: $projekt, ')
          ..write('titel: $titel, ')
          ..write('inhalt: $inhalt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(art, eintrag, projekt, titel, inhalt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SuchindexData &&
          other.art == this.art &&
          other.eintrag == this.eintrag &&
          other.projekt == this.projekt &&
          other.titel == this.titel &&
          other.inhalt == this.inhalt);
}

class SuchindexCompanion extends UpdateCompanion<SuchindexData> {
  final Value<String> art;
  final Value<String> eintrag;
  final Value<String> projekt;
  final Value<String> titel;
  final Value<String> inhalt;
  final Value<int> rowid;
  const SuchindexCompanion({
    this.art = const Value.absent(),
    this.eintrag = const Value.absent(),
    this.projekt = const Value.absent(),
    this.titel = const Value.absent(),
    this.inhalt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SuchindexCompanion.insert({
    required String art,
    required String eintrag,
    required String projekt,
    required String titel,
    required String inhalt,
    this.rowid = const Value.absent(),
  }) : art = Value(art),
       eintrag = Value(eintrag),
       projekt = Value(projekt),
       titel = Value(titel),
       inhalt = Value(inhalt);
  static Insertable<SuchindexData> custom({
    Expression<String>? art,
    Expression<String>? eintrag,
    Expression<String>? projekt,
    Expression<String>? titel,
    Expression<String>? inhalt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (art != null) 'art': art,
      if (eintrag != null) 'eintrag': eintrag,
      if (projekt != null) 'projekt': projekt,
      if (titel != null) 'titel': titel,
      if (inhalt != null) 'inhalt': inhalt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SuchindexCompanion copyWith({
    Value<String>? art,
    Value<String>? eintrag,
    Value<String>? projekt,
    Value<String>? titel,
    Value<String>? inhalt,
    Value<int>? rowid,
  }) {
    return SuchindexCompanion(
      art: art ?? this.art,
      eintrag: eintrag ?? this.eintrag,
      projekt: projekt ?? this.projekt,
      titel: titel ?? this.titel,
      inhalt: inhalt ?? this.inhalt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (art.present) {
      map['art'] = Variable<String>(art.value);
    }
    if (eintrag.present) {
      map['eintrag'] = Variable<String>(eintrag.value);
    }
    if (projekt.present) {
      map['projekt'] = Variable<String>(projekt.value);
    }
    if (titel.present) {
      map['titel'] = Variable<String>(titel.value);
    }
    if (inhalt.present) {
      map['inhalt'] = Variable<String>(inhalt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SuchindexCompanion(')
          ..write('art: $art, ')
          ..write('eintrag: $eintrag, ')
          ..write('projekt: $projekt, ')
          ..write('titel: $titel, ')
          ..write('inhalt: $inhalt, ')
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

class $SeitenTexteTable extends SeitenTexte
    with TableInfo<$SeitenTexteTable, SeitenTextZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeitenTexteTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _klartextMeta = const VerificationMeta(
    'klartext',
  );
  @override
  late final GeneratedColumn<String> klartext = GeneratedColumn<String>(
    'klartext',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, hlc, klartext];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'seiten_texte';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeitenTextZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('klartext')) {
      context.handle(
        _klartextMeta,
        klartext.isAcceptableOrUnknown(data['klartext']!, _klartextMeta),
      );
    } else if (isInserting) {
      context.missing(_klartextMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SeitenTextZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeitenTextZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      klartext: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}klartext'],
      )!,
    );
  }

  @override
  $SeitenTexteTable createAlias(String alias) {
    return $SeitenTexteTable(attachedDatabase, alias);
  }
}

class SeitenTextZeile extends DataClass implements Insertable<SeitenTextZeile> {
  final String id;

  /// Fassung, aus der der Text stammt (die neueste gewinnt).
  final String hlc;
  final String klartext;
  const SeitenTextZeile({
    required this.id,
    required this.hlc,
    required this.klartext,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['hlc'] = Variable<String>(hlc);
    map['klartext'] = Variable<String>(klartext);
    return map;
  }

  SeitenTexteCompanion toCompanion(bool nullToAbsent) {
    return SeitenTexteCompanion(
      id: Value(id),
      hlc: Value(hlc),
      klartext: Value(klartext),
    );
  }

  factory SeitenTextZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeitenTextZeile(
      id: serializer.fromJson<String>(json['id']),
      hlc: serializer.fromJson<String>(json['hlc']),
      klartext: serializer.fromJson<String>(json['klartext']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'hlc': serializer.toJson<String>(hlc),
      'klartext': serializer.toJson<String>(klartext),
    };
  }

  SeitenTextZeile copyWith({String? id, String? hlc, String? klartext}) =>
      SeitenTextZeile(
        id: id ?? this.id,
        hlc: hlc ?? this.hlc,
        klartext: klartext ?? this.klartext,
      );
  SeitenTextZeile copyWithCompanion(SeitenTexteCompanion data) {
    return SeitenTextZeile(
      id: data.id.present ? data.id.value : this.id,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      klartext: data.klartext.present ? data.klartext.value : this.klartext,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeitenTextZeile(')
          ..write('id: $id, ')
          ..write('hlc: $hlc, ')
          ..write('klartext: $klartext')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, hlc, klartext);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeitenTextZeile &&
          other.id == this.id &&
          other.hlc == this.hlc &&
          other.klartext == this.klartext);
}

class SeitenTexteCompanion extends UpdateCompanion<SeitenTextZeile> {
  final Value<String> id;
  final Value<String> hlc;
  final Value<String> klartext;
  final Value<int> rowid;
  const SeitenTexteCompanion({
    this.id = const Value.absent(),
    this.hlc = const Value.absent(),
    this.klartext = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SeitenTexteCompanion.insert({
    required String id,
    required String hlc,
    required String klartext,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       hlc = Value(hlc),
       klartext = Value(klartext);
  static Insertable<SeitenTextZeile> custom({
    Expression<String>? id,
    Expression<String>? hlc,
    Expression<String>? klartext,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (hlc != null) 'hlc': hlc,
      if (klartext != null) 'klartext': klartext,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SeitenTexteCompanion copyWith({
    Value<String>? id,
    Value<String>? hlc,
    Value<String>? klartext,
    Value<int>? rowid,
  }) {
    return SeitenTexteCompanion(
      id: id ?? this.id,
      hlc: hlc ?? this.hlc,
      klartext: klartext ?? this.klartext,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (klartext.present) {
      map['klartext'] = Variable<String>(klartext.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeitenTexteCompanion(')
          ..write('id: $id, ')
          ..write('hlc: $hlc, ')
          ..write('klartext: $klartext, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ElementeTable extends Elemente
    with TableInfo<$ElementeTable, ElementZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ElementeTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seiteIdMeta = const VerificationMeta(
    'seiteId',
  );
  @override
  late final GeneratedColumn<String> seiteId = GeneratedColumn<String>(
    'seite_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artMeta = const VerificationMeta('art');
  @override
  late final GeneratedColumn<String> art = GeneratedColumn<String>(
    'art',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xMeta = const VerificationMeta('x');
  @override
  late final GeneratedColumn<double> x = GeneratedColumn<double>(
    'x',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yMeta = const VerificationMeta('y');
  @override
  late final GeneratedColumn<double> y = GeneratedColumn<double>(
    'y',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _breiteMeta = const VerificationMeta('breite');
  @override
  late final GeneratedColumn<double> breite = GeneratedColumn<double>(
    'breite',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hoeheMeta = const VerificationMeta('hoehe');
  @override
  late final GeneratedColumn<double> hoehe = GeneratedColumn<double>(
    'hoehe',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _drehungMeta = const VerificationMeta(
    'drehung',
  );
  @override
  late final GeneratedColumn<double> drehung = GeneratedColumn<double>(
    'drehung',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _inhaltMeta = const VerificationMeta('inhalt');
  @override
  late final GeneratedColumn<String> inhalt = GeneratedColumn<String>(
    'inhalt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dateiMeta = const VerificationMeta('datei');
  @override
  late final GeneratedColumn<String> datei = GeneratedColumn<String>(
    'datei',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  stil = GeneratedColumn<String>(
    'stil',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  ).withConverter<Map<String, Object?>>($ElementeTable.$converterstil);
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
  static const VerificationMeta _ebeneIdMeta = const VerificationMeta(
    'ebeneId',
  );
  @override
  late final GeneratedColumn<String> ebeneId = GeneratedColumn<String>(
    'ebene_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stilIdMeta = const VerificationMeta('stilId');
  @override
  late final GeneratedColumn<String> stilId = GeneratedColumn<String>(
    'stil_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    seiteId,
    art,
    x,
    y,
    breite,
    hoehe,
    drehung,
    reihenfolge,
    inhalt,
    datei,
    stil,
    geloeschtAm,
    elternId,
    ebeneId,
    stilId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'elemente';
  @override
  VerificationContext validateIntegrity(
    Insertable<ElementZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('seite_id')) {
      context.handle(
        _seiteIdMeta,
        seiteId.isAcceptableOrUnknown(data['seite_id']!, _seiteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_seiteIdMeta);
    }
    if (data.containsKey('art')) {
      context.handle(
        _artMeta,
        art.isAcceptableOrUnknown(data['art']!, _artMeta),
      );
    } else if (isInserting) {
      context.missing(_artMeta);
    }
    if (data.containsKey('x')) {
      context.handle(_xMeta, x.isAcceptableOrUnknown(data['x']!, _xMeta));
    } else if (isInserting) {
      context.missing(_xMeta);
    }
    if (data.containsKey('y')) {
      context.handle(_yMeta, y.isAcceptableOrUnknown(data['y']!, _yMeta));
    } else if (isInserting) {
      context.missing(_yMeta);
    }
    if (data.containsKey('breite')) {
      context.handle(
        _breiteMeta,
        breite.isAcceptableOrUnknown(data['breite']!, _breiteMeta),
      );
    } else if (isInserting) {
      context.missing(_breiteMeta);
    }
    if (data.containsKey('hoehe')) {
      context.handle(
        _hoeheMeta,
        hoehe.isAcceptableOrUnknown(data['hoehe']!, _hoeheMeta),
      );
    } else if (isInserting) {
      context.missing(_hoeheMeta);
    }
    if (data.containsKey('drehung')) {
      context.handle(
        _drehungMeta,
        drehung.isAcceptableOrUnknown(data['drehung']!, _drehungMeta),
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
    if (data.containsKey('inhalt')) {
      context.handle(
        _inhaltMeta,
        inhalt.isAcceptableOrUnknown(data['inhalt']!, _inhaltMeta),
      );
    }
    if (data.containsKey('datei')) {
      context.handle(
        _dateiMeta,
        datei.isAcceptableOrUnknown(data['datei']!, _dateiMeta),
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
    if (data.containsKey('eltern_id')) {
      context.handle(
        _elternIdMeta,
        elternId.isAcceptableOrUnknown(data['eltern_id']!, _elternIdMeta),
      );
    }
    if (data.containsKey('ebene_id')) {
      context.handle(
        _ebeneIdMeta,
        ebeneId.isAcceptableOrUnknown(data['ebene_id']!, _ebeneIdMeta),
      );
    }
    if (data.containsKey('stil_id')) {
      context.handle(
        _stilIdMeta,
        stilId.isAcceptableOrUnknown(data['stil_id']!, _stilIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ElementZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ElementZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      seiteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seite_id'],
      )!,
      art: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}art'],
      )!,
      x: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}x'],
      )!,
      y: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}y'],
      )!,
      breite: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}breite'],
      )!,
      hoehe: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hoehe'],
      )!,
      drehung: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}drehung'],
      )!,
      reihenfolge: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reihenfolge'],
      )!,
      inhalt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inhalt'],
      )!,
      datei: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}datei'],
      ),
      stil: $ElementeTable.$converterstil.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}stil'],
        )!,
      ),
      geloeschtAm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}geloescht_am'],
      ),
      elternId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}eltern_id'],
      ),
      ebeneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ebene_id'],
      ),
      stilId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stil_id'],
      ),
    );
  }

  @override
  $ElementeTable createAlias(String alias) {
    return $ElementeTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, Object?>, String> $converterstil =
      const KarteAlsJson();
}

class ElementZeile extends DataClass implements Insertable<ElementZeile> {
  final String id;
  final String seiteId;
  final String art;
  final double x;
  final double y;
  final double breite;
  final double hoehe;
  final double drehung;
  final String reihenfolge;
  final String inhalt;
  final String? datei;
  final Map<String, Object?> stil;
  final DateTime? geloeschtAm;

  /// Gruppe oder Rahmen, Ebene und benannter Stil (ab Schema 10, Phase 4).
  final String? elternId;
  final String? ebeneId;
  final String? stilId;
  const ElementZeile({
    required this.id,
    required this.seiteId,
    required this.art,
    required this.x,
    required this.y,
    required this.breite,
    required this.hoehe,
    required this.drehung,
    required this.reihenfolge,
    required this.inhalt,
    this.datei,
    required this.stil,
    this.geloeschtAm,
    this.elternId,
    this.ebeneId,
    this.stilId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['seite_id'] = Variable<String>(seiteId);
    map['art'] = Variable<String>(art);
    map['x'] = Variable<double>(x);
    map['y'] = Variable<double>(y);
    map['breite'] = Variable<double>(breite);
    map['hoehe'] = Variable<double>(hoehe);
    map['drehung'] = Variable<double>(drehung);
    map['reihenfolge'] = Variable<String>(reihenfolge);
    map['inhalt'] = Variable<String>(inhalt);
    if (!nullToAbsent || datei != null) {
      map['datei'] = Variable<String>(datei);
    }
    {
      map['stil'] = Variable<String>($ElementeTable.$converterstil.toSql(stil));
    }
    if (!nullToAbsent || geloeschtAm != null) {
      map['geloescht_am'] = Variable<DateTime>(geloeschtAm);
    }
    if (!nullToAbsent || elternId != null) {
      map['eltern_id'] = Variable<String>(elternId);
    }
    if (!nullToAbsent || ebeneId != null) {
      map['ebene_id'] = Variable<String>(ebeneId);
    }
    if (!nullToAbsent || stilId != null) {
      map['stil_id'] = Variable<String>(stilId);
    }
    return map;
  }

  ElementeCompanion toCompanion(bool nullToAbsent) {
    return ElementeCompanion(
      id: Value(id),
      seiteId: Value(seiteId),
      art: Value(art),
      x: Value(x),
      y: Value(y),
      breite: Value(breite),
      hoehe: Value(hoehe),
      drehung: Value(drehung),
      reihenfolge: Value(reihenfolge),
      inhalt: Value(inhalt),
      datei: datei == null && nullToAbsent
          ? const Value.absent()
          : Value(datei),
      stil: Value(stil),
      geloeschtAm: geloeschtAm == null && nullToAbsent
          ? const Value.absent()
          : Value(geloeschtAm),
      elternId: elternId == null && nullToAbsent
          ? const Value.absent()
          : Value(elternId),
      ebeneId: ebeneId == null && nullToAbsent
          ? const Value.absent()
          : Value(ebeneId),
      stilId: stilId == null && nullToAbsent
          ? const Value.absent()
          : Value(stilId),
    );
  }

  factory ElementZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ElementZeile(
      id: serializer.fromJson<String>(json['id']),
      seiteId: serializer.fromJson<String>(json['seiteId']),
      art: serializer.fromJson<String>(json['art']),
      x: serializer.fromJson<double>(json['x']),
      y: serializer.fromJson<double>(json['y']),
      breite: serializer.fromJson<double>(json['breite']),
      hoehe: serializer.fromJson<double>(json['hoehe']),
      drehung: serializer.fromJson<double>(json['drehung']),
      reihenfolge: serializer.fromJson<String>(json['reihenfolge']),
      inhalt: serializer.fromJson<String>(json['inhalt']),
      datei: serializer.fromJson<String?>(json['datei']),
      stil: serializer.fromJson<Map<String, Object?>>(json['stil']),
      geloeschtAm: serializer.fromJson<DateTime?>(json['geloeschtAm']),
      elternId: serializer.fromJson<String?>(json['elternId']),
      ebeneId: serializer.fromJson<String?>(json['ebeneId']),
      stilId: serializer.fromJson<String?>(json['stilId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'seiteId': serializer.toJson<String>(seiteId),
      'art': serializer.toJson<String>(art),
      'x': serializer.toJson<double>(x),
      'y': serializer.toJson<double>(y),
      'breite': serializer.toJson<double>(breite),
      'hoehe': serializer.toJson<double>(hoehe),
      'drehung': serializer.toJson<double>(drehung),
      'reihenfolge': serializer.toJson<String>(reihenfolge),
      'inhalt': serializer.toJson<String>(inhalt),
      'datei': serializer.toJson<String?>(datei),
      'stil': serializer.toJson<Map<String, Object?>>(stil),
      'geloeschtAm': serializer.toJson<DateTime?>(geloeschtAm),
      'elternId': serializer.toJson<String?>(elternId),
      'ebeneId': serializer.toJson<String?>(ebeneId),
      'stilId': serializer.toJson<String?>(stilId),
    };
  }

  ElementZeile copyWith({
    String? id,
    String? seiteId,
    String? art,
    double? x,
    double? y,
    double? breite,
    double? hoehe,
    double? drehung,
    String? reihenfolge,
    String? inhalt,
    Value<String?> datei = const Value.absent(),
    Map<String, Object?>? stil,
    Value<DateTime?> geloeschtAm = const Value.absent(),
    Value<String?> elternId = const Value.absent(),
    Value<String?> ebeneId = const Value.absent(),
    Value<String?> stilId = const Value.absent(),
  }) => ElementZeile(
    id: id ?? this.id,
    seiteId: seiteId ?? this.seiteId,
    art: art ?? this.art,
    x: x ?? this.x,
    y: y ?? this.y,
    breite: breite ?? this.breite,
    hoehe: hoehe ?? this.hoehe,
    drehung: drehung ?? this.drehung,
    reihenfolge: reihenfolge ?? this.reihenfolge,
    inhalt: inhalt ?? this.inhalt,
    datei: datei.present ? datei.value : this.datei,
    stil: stil ?? this.stil,
    geloeschtAm: geloeschtAm.present ? geloeschtAm.value : this.geloeschtAm,
    elternId: elternId.present ? elternId.value : this.elternId,
    ebeneId: ebeneId.present ? ebeneId.value : this.ebeneId,
    stilId: stilId.present ? stilId.value : this.stilId,
  );
  ElementZeile copyWithCompanion(ElementeCompanion data) {
    return ElementZeile(
      id: data.id.present ? data.id.value : this.id,
      seiteId: data.seiteId.present ? data.seiteId.value : this.seiteId,
      art: data.art.present ? data.art.value : this.art,
      x: data.x.present ? data.x.value : this.x,
      y: data.y.present ? data.y.value : this.y,
      breite: data.breite.present ? data.breite.value : this.breite,
      hoehe: data.hoehe.present ? data.hoehe.value : this.hoehe,
      drehung: data.drehung.present ? data.drehung.value : this.drehung,
      reihenfolge: data.reihenfolge.present
          ? data.reihenfolge.value
          : this.reihenfolge,
      inhalt: data.inhalt.present ? data.inhalt.value : this.inhalt,
      datei: data.datei.present ? data.datei.value : this.datei,
      stil: data.stil.present ? data.stil.value : this.stil,
      geloeschtAm: data.geloeschtAm.present
          ? data.geloeschtAm.value
          : this.geloeschtAm,
      elternId: data.elternId.present ? data.elternId.value : this.elternId,
      ebeneId: data.ebeneId.present ? data.ebeneId.value : this.ebeneId,
      stilId: data.stilId.present ? data.stilId.value : this.stilId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ElementZeile(')
          ..write('id: $id, ')
          ..write('seiteId: $seiteId, ')
          ..write('art: $art, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('breite: $breite, ')
          ..write('hoehe: $hoehe, ')
          ..write('drehung: $drehung, ')
          ..write('reihenfolge: $reihenfolge, ')
          ..write('inhalt: $inhalt, ')
          ..write('datei: $datei, ')
          ..write('stil: $stil, ')
          ..write('geloeschtAm: $geloeschtAm, ')
          ..write('elternId: $elternId, ')
          ..write('ebeneId: $ebeneId, ')
          ..write('stilId: $stilId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    seiteId,
    art,
    x,
    y,
    breite,
    hoehe,
    drehung,
    reihenfolge,
    inhalt,
    datei,
    stil,
    geloeschtAm,
    elternId,
    ebeneId,
    stilId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ElementZeile &&
          other.id == this.id &&
          other.seiteId == this.seiteId &&
          other.art == this.art &&
          other.x == this.x &&
          other.y == this.y &&
          other.breite == this.breite &&
          other.hoehe == this.hoehe &&
          other.drehung == this.drehung &&
          other.reihenfolge == this.reihenfolge &&
          other.inhalt == this.inhalt &&
          other.datei == this.datei &&
          other.stil == this.stil &&
          other.geloeschtAm == this.geloeschtAm &&
          other.elternId == this.elternId &&
          other.ebeneId == this.ebeneId &&
          other.stilId == this.stilId);
}

class ElementeCompanion extends UpdateCompanion<ElementZeile> {
  final Value<String> id;
  final Value<String> seiteId;
  final Value<String> art;
  final Value<double> x;
  final Value<double> y;
  final Value<double> breite;
  final Value<double> hoehe;
  final Value<double> drehung;
  final Value<String> reihenfolge;
  final Value<String> inhalt;
  final Value<String?> datei;
  final Value<Map<String, Object?>> stil;
  final Value<DateTime?> geloeschtAm;
  final Value<String?> elternId;
  final Value<String?> ebeneId;
  final Value<String?> stilId;
  final Value<int> rowid;
  const ElementeCompanion({
    this.id = const Value.absent(),
    this.seiteId = const Value.absent(),
    this.art = const Value.absent(),
    this.x = const Value.absent(),
    this.y = const Value.absent(),
    this.breite = const Value.absent(),
    this.hoehe = const Value.absent(),
    this.drehung = const Value.absent(),
    this.reihenfolge = const Value.absent(),
    this.inhalt = const Value.absent(),
    this.datei = const Value.absent(),
    this.stil = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.elternId = const Value.absent(),
    this.ebeneId = const Value.absent(),
    this.stilId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ElementeCompanion.insert({
    required String id,
    required String seiteId,
    required String art,
    required double x,
    required double y,
    required double breite,
    required double hoehe,
    this.drehung = const Value.absent(),
    required String reihenfolge,
    this.inhalt = const Value.absent(),
    this.datei = const Value.absent(),
    this.stil = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.elternId = const Value.absent(),
    this.ebeneId = const Value.absent(),
    this.stilId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       seiteId = Value(seiteId),
       art = Value(art),
       x = Value(x),
       y = Value(y),
       breite = Value(breite),
       hoehe = Value(hoehe),
       reihenfolge = Value(reihenfolge);
  static Insertable<ElementZeile> custom({
    Expression<String>? id,
    Expression<String>? seiteId,
    Expression<String>? art,
    Expression<double>? x,
    Expression<double>? y,
    Expression<double>? breite,
    Expression<double>? hoehe,
    Expression<double>? drehung,
    Expression<String>? reihenfolge,
    Expression<String>? inhalt,
    Expression<String>? datei,
    Expression<String>? stil,
    Expression<DateTime>? geloeschtAm,
    Expression<String>? elternId,
    Expression<String>? ebeneId,
    Expression<String>? stilId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (seiteId != null) 'seite_id': seiteId,
      if (art != null) 'art': art,
      if (x != null) 'x': x,
      if (y != null) 'y': y,
      if (breite != null) 'breite': breite,
      if (hoehe != null) 'hoehe': hoehe,
      if (drehung != null) 'drehung': drehung,
      if (reihenfolge != null) 'reihenfolge': reihenfolge,
      if (inhalt != null) 'inhalt': inhalt,
      if (datei != null) 'datei': datei,
      if (stil != null) 'stil': stil,
      if (geloeschtAm != null) 'geloescht_am': geloeschtAm,
      if (elternId != null) 'eltern_id': elternId,
      if (ebeneId != null) 'ebene_id': ebeneId,
      if (stilId != null) 'stil_id': stilId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ElementeCompanion copyWith({
    Value<String>? id,
    Value<String>? seiteId,
    Value<String>? art,
    Value<double>? x,
    Value<double>? y,
    Value<double>? breite,
    Value<double>? hoehe,
    Value<double>? drehung,
    Value<String>? reihenfolge,
    Value<String>? inhalt,
    Value<String?>? datei,
    Value<Map<String, Object?>>? stil,
    Value<DateTime?>? geloeschtAm,
    Value<String?>? elternId,
    Value<String?>? ebeneId,
    Value<String?>? stilId,
    Value<int>? rowid,
  }) {
    return ElementeCompanion(
      id: id ?? this.id,
      seiteId: seiteId ?? this.seiteId,
      art: art ?? this.art,
      x: x ?? this.x,
      y: y ?? this.y,
      breite: breite ?? this.breite,
      hoehe: hoehe ?? this.hoehe,
      drehung: drehung ?? this.drehung,
      reihenfolge: reihenfolge ?? this.reihenfolge,
      inhalt: inhalt ?? this.inhalt,
      datei: datei ?? this.datei,
      stil: stil ?? this.stil,
      geloeschtAm: geloeschtAm ?? this.geloeschtAm,
      elternId: elternId ?? this.elternId,
      ebeneId: ebeneId ?? this.ebeneId,
      stilId: stilId ?? this.stilId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (seiteId.present) {
      map['seite_id'] = Variable<String>(seiteId.value);
    }
    if (art.present) {
      map['art'] = Variable<String>(art.value);
    }
    if (x.present) {
      map['x'] = Variable<double>(x.value);
    }
    if (y.present) {
      map['y'] = Variable<double>(y.value);
    }
    if (breite.present) {
      map['breite'] = Variable<double>(breite.value);
    }
    if (hoehe.present) {
      map['hoehe'] = Variable<double>(hoehe.value);
    }
    if (drehung.present) {
      map['drehung'] = Variable<double>(drehung.value);
    }
    if (reihenfolge.present) {
      map['reihenfolge'] = Variable<String>(reihenfolge.value);
    }
    if (inhalt.present) {
      map['inhalt'] = Variable<String>(inhalt.value);
    }
    if (datei.present) {
      map['datei'] = Variable<String>(datei.value);
    }
    if (stil.present) {
      map['stil'] = Variable<String>(
        $ElementeTable.$converterstil.toSql(stil.value),
      );
    }
    if (geloeschtAm.present) {
      map['geloescht_am'] = Variable<DateTime>(geloeschtAm.value);
    }
    if (elternId.present) {
      map['eltern_id'] = Variable<String>(elternId.value);
    }
    if (ebeneId.present) {
      map['ebene_id'] = Variable<String>(ebeneId.value);
    }
    if (stilId.present) {
      map['stil_id'] = Variable<String>(stilId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ElementeCompanion(')
          ..write('id: $id, ')
          ..write('seiteId: $seiteId, ')
          ..write('art: $art, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('breite: $breite, ')
          ..write('hoehe: $hoehe, ')
          ..write('drehung: $drehung, ')
          ..write('reihenfolge: $reihenfolge, ')
          ..write('inhalt: $inhalt, ')
          ..write('datei: $datei, ')
          ..write('stil: $stil, ')
          ..write('geloeschtAm: $geloeschtAm, ')
          ..write('elternId: $elternId, ')
          ..write('ebeneId: $ebeneId, ')
          ..write('stilId: $stilId, ')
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

class $EingaengeTable extends Eingaenge
    with TableInfo<$EingaengeTable, EingangZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EingaengeTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artMeta = const VerificationMeta('art');
  @override
  late final GeneratedColumn<String> art = GeneratedColumn<String>(
    'art',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inhaltMeta = const VerificationMeta('inhalt');
  @override
  late final GeneratedColumn<String> inhalt = GeneratedColumn<String>(
    'inhalt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateiMeta = const VerificationMeta('datei');
  @override
  late final GeneratedColumn<String> datei = GeneratedColumn<String>(
    'datei',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  angaben = GeneratedColumn<String>(
    'angaben',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  ).withConverter<Map<String, Object?>>($EingaengeTable.$converterangaben);
  static const VerificationMeta _erstelltAmMeta = const VerificationMeta(
    'erstelltAm',
  );
  @override
  late final GeneratedColumn<DateTime> erstelltAm = GeneratedColumn<DateTime>(
    'erstellt_am',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _einsortiertAmMeta = const VerificationMeta(
    'einsortiertAm',
  );
  @override
  late final GeneratedColumn<DateTime> einsortiertAm =
      GeneratedColumn<DateTime>(
        'einsortiert_am',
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
    art,
    inhalt,
    datei,
    notiz,
    angaben,
    erstelltAm,
    einsortiertAm,
    geloeschtAm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'eingaenge';
  @override
  VerificationContext validateIntegrity(
    Insertable<EingangZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('art')) {
      context.handle(
        _artMeta,
        art.isAcceptableOrUnknown(data['art']!, _artMeta),
      );
    } else if (isInserting) {
      context.missing(_artMeta);
    }
    if (data.containsKey('inhalt')) {
      context.handle(
        _inhaltMeta,
        inhalt.isAcceptableOrUnknown(data['inhalt']!, _inhaltMeta),
      );
    } else if (isInserting) {
      context.missing(_inhaltMeta);
    }
    if (data.containsKey('datei')) {
      context.handle(
        _dateiMeta,
        datei.isAcceptableOrUnknown(data['datei']!, _dateiMeta),
      );
    }
    if (data.containsKey('notiz')) {
      context.handle(
        _notizMeta,
        notiz.isAcceptableOrUnknown(data['notiz']!, _notizMeta),
      );
    }
    if (data.containsKey('erstellt_am')) {
      context.handle(
        _erstelltAmMeta,
        erstelltAm.isAcceptableOrUnknown(data['erstellt_am']!, _erstelltAmMeta),
      );
    } else if (isInserting) {
      context.missing(_erstelltAmMeta);
    }
    if (data.containsKey('einsortiert_am')) {
      context.handle(
        _einsortiertAmMeta,
        einsortiertAm.isAcceptableOrUnknown(
          data['einsortiert_am']!,
          _einsortiertAmMeta,
        ),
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
  EingangZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EingangZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      art: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}art'],
      )!,
      inhalt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inhalt'],
      )!,
      datei: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}datei'],
      ),
      notiz: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notiz'],
      )!,
      angaben: $EingaengeTable.$converterangaben.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}angaben'],
        )!,
      ),
      erstelltAm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}erstellt_am'],
      )!,
      einsortiertAm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}einsortiert_am'],
      ),
      geloeschtAm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}geloescht_am'],
      ),
    );
  }

  @override
  $EingaengeTable createAlias(String alias) {
    return $EingaengeTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, Object?>, String> $converterangaben =
      const KarteAlsJson();
}

class EingangZeile extends DataClass implements Insertable<EingangZeile> {
  final String id;
  final String art;
  final String inhalt;
  final String? datei;
  final String notiz;
  final Map<String, Object?> angaben;
  final DateTime erstelltAm;
  final DateTime? einsortiertAm;
  final DateTime? geloeschtAm;
  const EingangZeile({
    required this.id,
    required this.art,
    required this.inhalt,
    this.datei,
    required this.notiz,
    required this.angaben,
    required this.erstelltAm,
    this.einsortiertAm,
    this.geloeschtAm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['art'] = Variable<String>(art);
    map['inhalt'] = Variable<String>(inhalt);
    if (!nullToAbsent || datei != null) {
      map['datei'] = Variable<String>(datei);
    }
    map['notiz'] = Variable<String>(notiz);
    {
      map['angaben'] = Variable<String>(
        $EingaengeTable.$converterangaben.toSql(angaben),
      );
    }
    map['erstellt_am'] = Variable<DateTime>(erstelltAm);
    if (!nullToAbsent || einsortiertAm != null) {
      map['einsortiert_am'] = Variable<DateTime>(einsortiertAm);
    }
    if (!nullToAbsent || geloeschtAm != null) {
      map['geloescht_am'] = Variable<DateTime>(geloeschtAm);
    }
    return map;
  }

  EingaengeCompanion toCompanion(bool nullToAbsent) {
    return EingaengeCompanion(
      id: Value(id),
      art: Value(art),
      inhalt: Value(inhalt),
      datei: datei == null && nullToAbsent
          ? const Value.absent()
          : Value(datei),
      notiz: Value(notiz),
      angaben: Value(angaben),
      erstelltAm: Value(erstelltAm),
      einsortiertAm: einsortiertAm == null && nullToAbsent
          ? const Value.absent()
          : Value(einsortiertAm),
      geloeschtAm: geloeschtAm == null && nullToAbsent
          ? const Value.absent()
          : Value(geloeschtAm),
    );
  }

  factory EingangZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EingangZeile(
      id: serializer.fromJson<String>(json['id']),
      art: serializer.fromJson<String>(json['art']),
      inhalt: serializer.fromJson<String>(json['inhalt']),
      datei: serializer.fromJson<String?>(json['datei']),
      notiz: serializer.fromJson<String>(json['notiz']),
      angaben: serializer.fromJson<Map<String, Object?>>(json['angaben']),
      erstelltAm: serializer.fromJson<DateTime>(json['erstelltAm']),
      einsortiertAm: serializer.fromJson<DateTime?>(json['einsortiertAm']),
      geloeschtAm: serializer.fromJson<DateTime?>(json['geloeschtAm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'art': serializer.toJson<String>(art),
      'inhalt': serializer.toJson<String>(inhalt),
      'datei': serializer.toJson<String?>(datei),
      'notiz': serializer.toJson<String>(notiz),
      'angaben': serializer.toJson<Map<String, Object?>>(angaben),
      'erstelltAm': serializer.toJson<DateTime>(erstelltAm),
      'einsortiertAm': serializer.toJson<DateTime?>(einsortiertAm),
      'geloeschtAm': serializer.toJson<DateTime?>(geloeschtAm),
    };
  }

  EingangZeile copyWith({
    String? id,
    String? art,
    String? inhalt,
    Value<String?> datei = const Value.absent(),
    String? notiz,
    Map<String, Object?>? angaben,
    DateTime? erstelltAm,
    Value<DateTime?> einsortiertAm = const Value.absent(),
    Value<DateTime?> geloeschtAm = const Value.absent(),
  }) => EingangZeile(
    id: id ?? this.id,
    art: art ?? this.art,
    inhalt: inhalt ?? this.inhalt,
    datei: datei.present ? datei.value : this.datei,
    notiz: notiz ?? this.notiz,
    angaben: angaben ?? this.angaben,
    erstelltAm: erstelltAm ?? this.erstelltAm,
    einsortiertAm: einsortiertAm.present
        ? einsortiertAm.value
        : this.einsortiertAm,
    geloeschtAm: geloeschtAm.present ? geloeschtAm.value : this.geloeschtAm,
  );
  EingangZeile copyWithCompanion(EingaengeCompanion data) {
    return EingangZeile(
      id: data.id.present ? data.id.value : this.id,
      art: data.art.present ? data.art.value : this.art,
      inhalt: data.inhalt.present ? data.inhalt.value : this.inhalt,
      datei: data.datei.present ? data.datei.value : this.datei,
      notiz: data.notiz.present ? data.notiz.value : this.notiz,
      angaben: data.angaben.present ? data.angaben.value : this.angaben,
      erstelltAm: data.erstelltAm.present
          ? data.erstelltAm.value
          : this.erstelltAm,
      einsortiertAm: data.einsortiertAm.present
          ? data.einsortiertAm.value
          : this.einsortiertAm,
      geloeschtAm: data.geloeschtAm.present
          ? data.geloeschtAm.value
          : this.geloeschtAm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EingangZeile(')
          ..write('id: $id, ')
          ..write('art: $art, ')
          ..write('inhalt: $inhalt, ')
          ..write('datei: $datei, ')
          ..write('notiz: $notiz, ')
          ..write('angaben: $angaben, ')
          ..write('erstelltAm: $erstelltAm, ')
          ..write('einsortiertAm: $einsortiertAm, ')
          ..write('geloeschtAm: $geloeschtAm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    art,
    inhalt,
    datei,
    notiz,
    angaben,
    erstelltAm,
    einsortiertAm,
    geloeschtAm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EingangZeile &&
          other.id == this.id &&
          other.art == this.art &&
          other.inhalt == this.inhalt &&
          other.datei == this.datei &&
          other.notiz == this.notiz &&
          other.angaben == this.angaben &&
          other.erstelltAm == this.erstelltAm &&
          other.einsortiertAm == this.einsortiertAm &&
          other.geloeschtAm == this.geloeschtAm);
}

class EingaengeCompanion extends UpdateCompanion<EingangZeile> {
  final Value<String> id;
  final Value<String> art;
  final Value<String> inhalt;
  final Value<String?> datei;
  final Value<String> notiz;
  final Value<Map<String, Object?>> angaben;
  final Value<DateTime> erstelltAm;
  final Value<DateTime?> einsortiertAm;
  final Value<DateTime?> geloeschtAm;
  final Value<int> rowid;
  const EingaengeCompanion({
    this.id = const Value.absent(),
    this.art = const Value.absent(),
    this.inhalt = const Value.absent(),
    this.datei = const Value.absent(),
    this.notiz = const Value.absent(),
    this.angaben = const Value.absent(),
    this.erstelltAm = const Value.absent(),
    this.einsortiertAm = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EingaengeCompanion.insert({
    required String id,
    required String art,
    required String inhalt,
    this.datei = const Value.absent(),
    this.notiz = const Value.absent(),
    this.angaben = const Value.absent(),
    required DateTime erstelltAm,
    this.einsortiertAm = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       art = Value(art),
       inhalt = Value(inhalt),
       erstelltAm = Value(erstelltAm);
  static Insertable<EingangZeile> custom({
    Expression<String>? id,
    Expression<String>? art,
    Expression<String>? inhalt,
    Expression<String>? datei,
    Expression<String>? notiz,
    Expression<String>? angaben,
    Expression<DateTime>? erstelltAm,
    Expression<DateTime>? einsortiertAm,
    Expression<DateTime>? geloeschtAm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (art != null) 'art': art,
      if (inhalt != null) 'inhalt': inhalt,
      if (datei != null) 'datei': datei,
      if (notiz != null) 'notiz': notiz,
      if (angaben != null) 'angaben': angaben,
      if (erstelltAm != null) 'erstellt_am': erstelltAm,
      if (einsortiertAm != null) 'einsortiert_am': einsortiertAm,
      if (geloeschtAm != null) 'geloescht_am': geloeschtAm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EingaengeCompanion copyWith({
    Value<String>? id,
    Value<String>? art,
    Value<String>? inhalt,
    Value<String?>? datei,
    Value<String>? notiz,
    Value<Map<String, Object?>>? angaben,
    Value<DateTime>? erstelltAm,
    Value<DateTime?>? einsortiertAm,
    Value<DateTime?>? geloeschtAm,
    Value<int>? rowid,
  }) {
    return EingaengeCompanion(
      id: id ?? this.id,
      art: art ?? this.art,
      inhalt: inhalt ?? this.inhalt,
      datei: datei ?? this.datei,
      notiz: notiz ?? this.notiz,
      angaben: angaben ?? this.angaben,
      erstelltAm: erstelltAm ?? this.erstelltAm,
      einsortiertAm: einsortiertAm ?? this.einsortiertAm,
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
    if (art.present) {
      map['art'] = Variable<String>(art.value);
    }
    if (inhalt.present) {
      map['inhalt'] = Variable<String>(inhalt.value);
    }
    if (datei.present) {
      map['datei'] = Variable<String>(datei.value);
    }
    if (notiz.present) {
      map['notiz'] = Variable<String>(notiz.value);
    }
    if (angaben.present) {
      map['angaben'] = Variable<String>(
        $EingaengeTable.$converterangaben.toSql(angaben.value),
      );
    }
    if (erstelltAm.present) {
      map['erstellt_am'] = Variable<DateTime>(erstelltAm.value);
    }
    if (einsortiertAm.present) {
      map['einsortiert_am'] = Variable<DateTime>(einsortiertAm.value);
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
    return (StringBuffer('EingaengeCompanion(')
          ..write('id: $id, ')
          ..write('art: $art, ')
          ..write('inhalt: $inhalt, ')
          ..write('datei: $datei, ')
          ..write('notiz: $notiz, ')
          ..write('angaben: $angaben, ')
          ..write('erstelltAm: $erstelltAm, ')
          ..write('einsortiertAm: $einsortiertAm, ')
          ..write('geloeschtAm: $geloeschtAm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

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
  static const VerificationMeta _terminIdMeta = const VerificationMeta(
    'terminId',
  );
  @override
  late final GeneratedColumn<String> terminId = GeneratedColumn<String>(
    'termin_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
    projektId,
    kalender,
    stichworte,
    terminId,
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
    if (data.containsKey('termin_id')) {
      context.handle(
        _terminIdMeta,
        terminId.isAcceptableOrUnknown(data['termin_id']!, _terminIdMeta),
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
      terminId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}termin_id'],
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

  /// Ab Schema 3: Zuordnung eines einzelnen Termins von Hand.
  final String? terminId;
  final DateTime? geloeschtAm;
  const KalenderRegelZeile({
    required this.id,
    required this.projektId,
    this.kalender,
    required this.stichworte,
    this.terminId,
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
    if (!nullToAbsent || terminId != null) {
      map['termin_id'] = Variable<String>(terminId);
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
      terminId: terminId == null && nullToAbsent
          ? const Value.absent()
          : Value(terminId),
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
      terminId: serializer.fromJson<String?>(json['terminId']),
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
      'terminId': serializer.toJson<String?>(terminId),
      'geloeschtAm': serializer.toJson<DateTime?>(geloeschtAm),
    };
  }

  KalenderRegelZeile copyWith({
    String? id,
    String? projektId,
    Value<String?> kalender = const Value.absent(),
    List<String>? stichworte,
    Value<String?> terminId = const Value.absent(),
    Value<DateTime?> geloeschtAm = const Value.absent(),
  }) => KalenderRegelZeile(
    id: id ?? this.id,
    projektId: projektId ?? this.projektId,
    kalender: kalender.present ? kalender.value : this.kalender,
    stichworte: stichworte ?? this.stichworte,
    terminId: terminId.present ? terminId.value : this.terminId,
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
      terminId: data.terminId.present ? data.terminId.value : this.terminId,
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
          ..write('terminId: $terminId, ')
          ..write('geloeschtAm: $geloeschtAm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, projektId, kalender, stichworte, terminId, geloeschtAm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KalenderRegelZeile &&
          other.id == this.id &&
          other.projektId == this.projektId &&
          other.kalender == this.kalender &&
          other.stichworte == this.stichworte &&
          other.terminId == this.terminId &&
          other.geloeschtAm == this.geloeschtAm);
}

class KalenderRegelnCompanion extends UpdateCompanion<KalenderRegelZeile> {
  final Value<String> id;
  final Value<String> projektId;
  final Value<String?> kalender;
  final Value<List<String>> stichworte;
  final Value<String?> terminId;
  final Value<DateTime?> geloeschtAm;
  final Value<int> rowid;
  const KalenderRegelnCompanion({
    this.id = const Value.absent(),
    this.projektId = const Value.absent(),
    this.kalender = const Value.absent(),
    this.stichworte = const Value.absent(),
    this.terminId = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KalenderRegelnCompanion.insert({
    required String id,
    required String projektId,
    this.kalender = const Value.absent(),
    this.stichworte = const Value.absent(),
    this.terminId = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projektId = Value(projektId);
  static Insertable<KalenderRegelZeile> custom({
    Expression<String>? id,
    Expression<String>? projektId,
    Expression<String>? kalender,
    Expression<String>? stichworte,
    Expression<String>? terminId,
    Expression<DateTime>? geloeschtAm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projektId != null) 'projekt_id': projektId,
      if (kalender != null) 'kalender': kalender,
      if (stichworte != null) 'stichworte': stichworte,
      if (terminId != null) 'termin_id': terminId,
      if (geloeschtAm != null) 'geloescht_am': geloeschtAm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KalenderRegelnCompanion copyWith({
    Value<String>? id,
    Value<String>? projektId,
    Value<String?>? kalender,
    Value<List<String>>? stichworte,
    Value<String?>? terminId,
    Value<DateTime?>? geloeschtAm,
    Value<int>? rowid,
  }) {
    return KalenderRegelnCompanion(
      id: id ?? this.id,
      projektId: projektId ?? this.projektId,
      kalender: kalender ?? this.kalender,
      stichworte: stichworte ?? this.stichworte,
      terminId: terminId ?? this.terminId,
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
    if (terminId.present) {
      map['termin_id'] = Variable<String>(terminId.value);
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
          ..write('terminId: $terminId, ')
          ..write('geloeschtAm: $geloeschtAm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TermineTable extends Termine with TableInfo<$TermineTable, TerminZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TermineTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<DateTime> start = GeneratedColumn<DateTime>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endeMeta = const VerificationMeta('ende');
  @override
  late final GeneratedColumn<DateTime> ende = GeneratedColumn<DateTime>(
    'ende',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ganztaegigMeta = const VerificationMeta(
    'ganztaegig',
  );
  @override
  late final GeneratedColumn<bool> ganztaegig = GeneratedColumn<bool>(
    'ganztaegig',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ganztaegig" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ortMeta = const VerificationMeta('ort');
  @override
  late final GeneratedColumn<String> ort = GeneratedColumn<String>(
    'ort',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _kalenderMeta = const VerificationMeta(
    'kalender',
  );
  @override
  late final GeneratedColumn<String> kalender = GeneratedColumn<String>(
    'kalender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _farbeMeta = const VerificationMeta('farbe');
  @override
  late final GeneratedColumn<String> farbe = GeneratedColumn<String>(
    'farbe',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    titel,
    start,
    ende,
    ganztaegig,
    ort,
    kalender,
    farbe,
    geloeschtAm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'termine';
  @override
  VerificationContext validateIntegrity(
    Insertable<TerminZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('titel')) {
      context.handle(
        _titelMeta,
        titel.isAcceptableOrUnknown(data['titel']!, _titelMeta),
      );
    } else if (isInserting) {
      context.missing(_titelMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('ende')) {
      context.handle(
        _endeMeta,
        ende.isAcceptableOrUnknown(data['ende']!, _endeMeta),
      );
    } else if (isInserting) {
      context.missing(_endeMeta);
    }
    if (data.containsKey('ganztaegig')) {
      context.handle(
        _ganztaegigMeta,
        ganztaegig.isAcceptableOrUnknown(data['ganztaegig']!, _ganztaegigMeta),
      );
    }
    if (data.containsKey('ort')) {
      context.handle(
        _ortMeta,
        ort.isAcceptableOrUnknown(data['ort']!, _ortMeta),
      );
    }
    if (data.containsKey('kalender')) {
      context.handle(
        _kalenderMeta,
        kalender.isAcceptableOrUnknown(data['kalender']!, _kalenderMeta),
      );
    }
    if (data.containsKey('farbe')) {
      context.handle(
        _farbeMeta,
        farbe.isAcceptableOrUnknown(data['farbe']!, _farbeMeta),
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
  TerminZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TerminZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      titel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titel'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start'],
      )!,
      ende: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ende'],
      )!,
      ganztaegig: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ganztaegig'],
      )!,
      ort: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ort'],
      )!,
      kalender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kalender'],
      )!,
      farbe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farbe'],
      )!,
      geloeschtAm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}geloescht_am'],
      ),
    );
  }

  @override
  $TermineTable createAlias(String alias) {
    return $TermineTable(attachedDatabase, alias);
  }
}

class TerminZeile extends DataClass implements Insertable<TerminZeile> {
  final String id;
  final String titel;
  final DateTime start;
  final DateTime ende;
  final bool ganztaegig;
  final String ort;
  final String kalender;
  final String farbe;
  final DateTime? geloeschtAm;
  const TerminZeile({
    required this.id,
    required this.titel,
    required this.start,
    required this.ende,
    required this.ganztaegig,
    required this.ort,
    required this.kalender,
    required this.farbe,
    this.geloeschtAm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['titel'] = Variable<String>(titel);
    map['start'] = Variable<DateTime>(start);
    map['ende'] = Variable<DateTime>(ende);
    map['ganztaegig'] = Variable<bool>(ganztaegig);
    map['ort'] = Variable<String>(ort);
    map['kalender'] = Variable<String>(kalender);
    map['farbe'] = Variable<String>(farbe);
    if (!nullToAbsent || geloeschtAm != null) {
      map['geloescht_am'] = Variable<DateTime>(geloeschtAm);
    }
    return map;
  }

  TermineCompanion toCompanion(bool nullToAbsent) {
    return TermineCompanion(
      id: Value(id),
      titel: Value(titel),
      start: Value(start),
      ende: Value(ende),
      ganztaegig: Value(ganztaegig),
      ort: Value(ort),
      kalender: Value(kalender),
      farbe: Value(farbe),
      geloeschtAm: geloeschtAm == null && nullToAbsent
          ? const Value.absent()
          : Value(geloeschtAm),
    );
  }

  factory TerminZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TerminZeile(
      id: serializer.fromJson<String>(json['id']),
      titel: serializer.fromJson<String>(json['titel']),
      start: serializer.fromJson<DateTime>(json['start']),
      ende: serializer.fromJson<DateTime>(json['ende']),
      ganztaegig: serializer.fromJson<bool>(json['ganztaegig']),
      ort: serializer.fromJson<String>(json['ort']),
      kalender: serializer.fromJson<String>(json['kalender']),
      farbe: serializer.fromJson<String>(json['farbe']),
      geloeschtAm: serializer.fromJson<DateTime?>(json['geloeschtAm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'titel': serializer.toJson<String>(titel),
      'start': serializer.toJson<DateTime>(start),
      'ende': serializer.toJson<DateTime>(ende),
      'ganztaegig': serializer.toJson<bool>(ganztaegig),
      'ort': serializer.toJson<String>(ort),
      'kalender': serializer.toJson<String>(kalender),
      'farbe': serializer.toJson<String>(farbe),
      'geloeschtAm': serializer.toJson<DateTime?>(geloeschtAm),
    };
  }

  TerminZeile copyWith({
    String? id,
    String? titel,
    DateTime? start,
    DateTime? ende,
    bool? ganztaegig,
    String? ort,
    String? kalender,
    String? farbe,
    Value<DateTime?> geloeschtAm = const Value.absent(),
  }) => TerminZeile(
    id: id ?? this.id,
    titel: titel ?? this.titel,
    start: start ?? this.start,
    ende: ende ?? this.ende,
    ganztaegig: ganztaegig ?? this.ganztaegig,
    ort: ort ?? this.ort,
    kalender: kalender ?? this.kalender,
    farbe: farbe ?? this.farbe,
    geloeschtAm: geloeschtAm.present ? geloeschtAm.value : this.geloeschtAm,
  );
  TerminZeile copyWithCompanion(TermineCompanion data) {
    return TerminZeile(
      id: data.id.present ? data.id.value : this.id,
      titel: data.titel.present ? data.titel.value : this.titel,
      start: data.start.present ? data.start.value : this.start,
      ende: data.ende.present ? data.ende.value : this.ende,
      ganztaegig: data.ganztaegig.present
          ? data.ganztaegig.value
          : this.ganztaegig,
      ort: data.ort.present ? data.ort.value : this.ort,
      kalender: data.kalender.present ? data.kalender.value : this.kalender,
      farbe: data.farbe.present ? data.farbe.value : this.farbe,
      geloeschtAm: data.geloeschtAm.present
          ? data.geloeschtAm.value
          : this.geloeschtAm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TerminZeile(')
          ..write('id: $id, ')
          ..write('titel: $titel, ')
          ..write('start: $start, ')
          ..write('ende: $ende, ')
          ..write('ganztaegig: $ganztaegig, ')
          ..write('ort: $ort, ')
          ..write('kalender: $kalender, ')
          ..write('farbe: $farbe, ')
          ..write('geloeschtAm: $geloeschtAm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    titel,
    start,
    ende,
    ganztaegig,
    ort,
    kalender,
    farbe,
    geloeschtAm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TerminZeile &&
          other.id == this.id &&
          other.titel == this.titel &&
          other.start == this.start &&
          other.ende == this.ende &&
          other.ganztaegig == this.ganztaegig &&
          other.ort == this.ort &&
          other.kalender == this.kalender &&
          other.farbe == this.farbe &&
          other.geloeschtAm == this.geloeschtAm);
}

class TermineCompanion extends UpdateCompanion<TerminZeile> {
  final Value<String> id;
  final Value<String> titel;
  final Value<DateTime> start;
  final Value<DateTime> ende;
  final Value<bool> ganztaegig;
  final Value<String> ort;
  final Value<String> kalender;
  final Value<String> farbe;
  final Value<DateTime?> geloeschtAm;
  final Value<int> rowid;
  const TermineCompanion({
    this.id = const Value.absent(),
    this.titel = const Value.absent(),
    this.start = const Value.absent(),
    this.ende = const Value.absent(),
    this.ganztaegig = const Value.absent(),
    this.ort = const Value.absent(),
    this.kalender = const Value.absent(),
    this.farbe = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TermineCompanion.insert({
    required String id,
    required String titel,
    required DateTime start,
    required DateTime ende,
    this.ganztaegig = const Value.absent(),
    this.ort = const Value.absent(),
    this.kalender = const Value.absent(),
    this.farbe = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       titel = Value(titel),
       start = Value(start),
       ende = Value(ende);
  static Insertable<TerminZeile> custom({
    Expression<String>? id,
    Expression<String>? titel,
    Expression<DateTime>? start,
    Expression<DateTime>? ende,
    Expression<bool>? ganztaegig,
    Expression<String>? ort,
    Expression<String>? kalender,
    Expression<String>? farbe,
    Expression<DateTime>? geloeschtAm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (titel != null) 'titel': titel,
      if (start != null) 'start': start,
      if (ende != null) 'ende': ende,
      if (ganztaegig != null) 'ganztaegig': ganztaegig,
      if (ort != null) 'ort': ort,
      if (kalender != null) 'kalender': kalender,
      if (farbe != null) 'farbe': farbe,
      if (geloeschtAm != null) 'geloescht_am': geloeschtAm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TermineCompanion copyWith({
    Value<String>? id,
    Value<String>? titel,
    Value<DateTime>? start,
    Value<DateTime>? ende,
    Value<bool>? ganztaegig,
    Value<String>? ort,
    Value<String>? kalender,
    Value<String>? farbe,
    Value<DateTime?>? geloeschtAm,
    Value<int>? rowid,
  }) {
    return TermineCompanion(
      id: id ?? this.id,
      titel: titel ?? this.titel,
      start: start ?? this.start,
      ende: ende ?? this.ende,
      ganztaegig: ganztaegig ?? this.ganztaegig,
      ort: ort ?? this.ort,
      kalender: kalender ?? this.kalender,
      farbe: farbe ?? this.farbe,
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
    if (titel.present) {
      map['titel'] = Variable<String>(titel.value);
    }
    if (start.present) {
      map['start'] = Variable<DateTime>(start.value);
    }
    if (ende.present) {
      map['ende'] = Variable<DateTime>(ende.value);
    }
    if (ganztaegig.present) {
      map['ganztaegig'] = Variable<bool>(ganztaegig.value);
    }
    if (ort.present) {
      map['ort'] = Variable<String>(ort.value);
    }
    if (kalender.present) {
      map['kalender'] = Variable<String>(kalender.value);
    }
    if (farbe.present) {
      map['farbe'] = Variable<String>(farbe.value);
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
    return (StringBuffer('TermineCompanion(')
          ..write('id: $id, ')
          ..write('titel: $titel, ')
          ..write('start: $start, ')
          ..write('ende: $ende, ')
          ..write('ganztaegig: $ganztaegig, ')
          ..write('ort: $ort, ')
          ..write('kalender: $kalender, ')
          ..write('farbe: $farbe, ')
          ..write('geloeschtAm: $geloeschtAm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StandardsTable extends Standards
    with TableInfo<$StandardsTable, StandardZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StandardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artMeta = const VerificationMeta('art');
  @override
  late final GeneratedColumn<String> art = GeneratedColumn<String>(
    'art',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  stil = GeneratedColumn<String>(
    'stil',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  ).withConverter<Map<String, Object?>>($StandardsTable.$converterstil);
  @override
  List<GeneratedColumn> get $columns => [id, art, projektId, stil];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'standards';
  @override
  VerificationContext validateIntegrity(
    Insertable<StandardZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('art')) {
      context.handle(
        _artMeta,
        art.isAcceptableOrUnknown(data['art']!, _artMeta),
      );
    } else if (isInserting) {
      context.missing(_artMeta);
    }
    if (data.containsKey('projekt_id')) {
      context.handle(
        _projektIdMeta,
        projektId.isAcceptableOrUnknown(data['projekt_id']!, _projektIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StandardZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StandardZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      art: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}art'],
      )!,
      projektId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}projekt_id'],
      ),
      stil: $StandardsTable.$converterstil.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}stil'],
        )!,
      ),
    );
  }

  @override
  $StandardsTable createAlias(String alias) {
    return $StandardsTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, Object?>, String> $converterstil =
      const KarteAlsJson();
}

class StandardZeile extends DataClass implements Insertable<StandardZeile> {
  final String id;
  final String art;
  final String? projektId;
  final Map<String, Object?> stil;
  const StandardZeile({
    required this.id,
    required this.art,
    this.projektId,
    required this.stil,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['art'] = Variable<String>(art);
    if (!nullToAbsent || projektId != null) {
      map['projekt_id'] = Variable<String>(projektId);
    }
    {
      map['stil'] = Variable<String>(
        $StandardsTable.$converterstil.toSql(stil),
      );
    }
    return map;
  }

  StandardsCompanion toCompanion(bool nullToAbsent) {
    return StandardsCompanion(
      id: Value(id),
      art: Value(art),
      projektId: projektId == null && nullToAbsent
          ? const Value.absent()
          : Value(projektId),
      stil: Value(stil),
    );
  }

  factory StandardZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StandardZeile(
      id: serializer.fromJson<String>(json['id']),
      art: serializer.fromJson<String>(json['art']),
      projektId: serializer.fromJson<String?>(json['projektId']),
      stil: serializer.fromJson<Map<String, Object?>>(json['stil']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'art': serializer.toJson<String>(art),
      'projektId': serializer.toJson<String?>(projektId),
      'stil': serializer.toJson<Map<String, Object?>>(stil),
    };
  }

  StandardZeile copyWith({
    String? id,
    String? art,
    Value<String?> projektId = const Value.absent(),
    Map<String, Object?>? stil,
  }) => StandardZeile(
    id: id ?? this.id,
    art: art ?? this.art,
    projektId: projektId.present ? projektId.value : this.projektId,
    stil: stil ?? this.stil,
  );
  StandardZeile copyWithCompanion(StandardsCompanion data) {
    return StandardZeile(
      id: data.id.present ? data.id.value : this.id,
      art: data.art.present ? data.art.value : this.art,
      projektId: data.projektId.present ? data.projektId.value : this.projektId,
      stil: data.stil.present ? data.stil.value : this.stil,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StandardZeile(')
          ..write('id: $id, ')
          ..write('art: $art, ')
          ..write('projektId: $projektId, ')
          ..write('stil: $stil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, art, projektId, stil);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StandardZeile &&
          other.id == this.id &&
          other.art == this.art &&
          other.projektId == this.projektId &&
          other.stil == this.stil);
}

class StandardsCompanion extends UpdateCompanion<StandardZeile> {
  final Value<String> id;
  final Value<String> art;
  final Value<String?> projektId;
  final Value<Map<String, Object?>> stil;
  final Value<int> rowid;
  const StandardsCompanion({
    this.id = const Value.absent(),
    this.art = const Value.absent(),
    this.projektId = const Value.absent(),
    this.stil = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StandardsCompanion.insert({
    required String id,
    required String art,
    this.projektId = const Value.absent(),
    this.stil = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       art = Value(art);
  static Insertable<StandardZeile> custom({
    Expression<String>? id,
    Expression<String>? art,
    Expression<String>? projektId,
    Expression<String>? stil,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (art != null) 'art': art,
      if (projektId != null) 'projekt_id': projektId,
      if (stil != null) 'stil': stil,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StandardsCompanion copyWith({
    Value<String>? id,
    Value<String>? art,
    Value<String?>? projektId,
    Value<Map<String, Object?>>? stil,
    Value<int>? rowid,
  }) {
    return StandardsCompanion(
      id: id ?? this.id,
      art: art ?? this.art,
      projektId: projektId ?? this.projektId,
      stil: stil ?? this.stil,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (art.present) {
      map['art'] = Variable<String>(art.value);
    }
    if (projektId.present) {
      map['projekt_id'] = Variable<String>(projektId.value);
    }
    if (stil.present) {
      map['stil'] = Variable<String>(
        $StandardsTable.$converterstil.toSql(stil.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StandardsCompanion(')
          ..write('id: $id, ')
          ..write('art: $art, ')
          ..write('projektId: $projektId, ')
          ..write('stil: $stil, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StileTable extends Stile with TableInfo<$StileTable, StilZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StileTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _projektIdMeta = const VerificationMeta(
    'projektId',
  );
  @override
  late final GeneratedColumn<String> projektId = GeneratedColumn<String>(
    'projekt_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, Object?>, String>
  stil = GeneratedColumn<String>(
    'stil',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  ).withConverter<Map<String, Object?>>($StileTable.$converterstil);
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
    name,
    projektId,
    stil,
    geloeschtAm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stile';
  @override
  VerificationContext validateIntegrity(
    Insertable<StilZeile> instance, {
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
    if (data.containsKey('projekt_id')) {
      context.handle(
        _projektIdMeta,
        projektId.isAcceptableOrUnknown(data['projekt_id']!, _projektIdMeta),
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
  StilZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StilZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      projektId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}projekt_id'],
      ),
      stil: $StileTable.$converterstil.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}stil'],
        )!,
      ),
      geloeschtAm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}geloescht_am'],
      ),
    );
  }

  @override
  $StileTable createAlias(String alias) {
    return $StileTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, Object?>, String> $converterstil =
      const KarteAlsJson();
}

class StilZeile extends DataClass implements Insertable<StilZeile> {
  final String id;
  final String name;
  final String? projektId;
  final Map<String, Object?> stil;
  final DateTime? geloeschtAm;
  const StilZeile({
    required this.id,
    required this.name,
    this.projektId,
    required this.stil,
    this.geloeschtAm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || projektId != null) {
      map['projekt_id'] = Variable<String>(projektId);
    }
    {
      map['stil'] = Variable<String>($StileTable.$converterstil.toSql(stil));
    }
    if (!nullToAbsent || geloeschtAm != null) {
      map['geloescht_am'] = Variable<DateTime>(geloeschtAm);
    }
    return map;
  }

  StileCompanion toCompanion(bool nullToAbsent) {
    return StileCompanion(
      id: Value(id),
      name: Value(name),
      projektId: projektId == null && nullToAbsent
          ? const Value.absent()
          : Value(projektId),
      stil: Value(stil),
      geloeschtAm: geloeschtAm == null && nullToAbsent
          ? const Value.absent()
          : Value(geloeschtAm),
    );
  }

  factory StilZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StilZeile(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      projektId: serializer.fromJson<String?>(json['projektId']),
      stil: serializer.fromJson<Map<String, Object?>>(json['stil']),
      geloeschtAm: serializer.fromJson<DateTime?>(json['geloeschtAm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'projektId': serializer.toJson<String?>(projektId),
      'stil': serializer.toJson<Map<String, Object?>>(stil),
      'geloeschtAm': serializer.toJson<DateTime?>(geloeschtAm),
    };
  }

  StilZeile copyWith({
    String? id,
    String? name,
    Value<String?> projektId = const Value.absent(),
    Map<String, Object?>? stil,
    Value<DateTime?> geloeschtAm = const Value.absent(),
  }) => StilZeile(
    id: id ?? this.id,
    name: name ?? this.name,
    projektId: projektId.present ? projektId.value : this.projektId,
    stil: stil ?? this.stil,
    geloeschtAm: geloeschtAm.present ? geloeschtAm.value : this.geloeschtAm,
  );
  StilZeile copyWithCompanion(StileCompanion data) {
    return StilZeile(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      projektId: data.projektId.present ? data.projektId.value : this.projektId,
      stil: data.stil.present ? data.stil.value : this.stil,
      geloeschtAm: data.geloeschtAm.present
          ? data.geloeschtAm.value
          : this.geloeschtAm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StilZeile(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('projektId: $projektId, ')
          ..write('stil: $stil, ')
          ..write('geloeschtAm: $geloeschtAm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, projektId, stil, geloeschtAm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StilZeile &&
          other.id == this.id &&
          other.name == this.name &&
          other.projektId == this.projektId &&
          other.stil == this.stil &&
          other.geloeschtAm == this.geloeschtAm);
}

class StileCompanion extends UpdateCompanion<StilZeile> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> projektId;
  final Value<Map<String, Object?>> stil;
  final Value<DateTime?> geloeschtAm;
  final Value<int> rowid;
  const StileCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.projektId = const Value.absent(),
    this.stil = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StileCompanion.insert({
    required String id,
    required String name,
    this.projektId = const Value.absent(),
    this.stil = const Value.absent(),
    this.geloeschtAm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<StilZeile> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? projektId,
    Expression<String>? stil,
    Expression<DateTime>? geloeschtAm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (projektId != null) 'projekt_id': projektId,
      if (stil != null) 'stil': stil,
      if (geloeschtAm != null) 'geloescht_am': geloeschtAm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StileCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? projektId,
    Value<Map<String, Object?>>? stil,
    Value<DateTime?>? geloeschtAm,
    Value<int>? rowid,
  }) {
    return StileCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      projektId: projektId ?? this.projektId,
      stil: stil ?? this.stil,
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
    if (projektId.present) {
      map['projekt_id'] = Variable<String>(projektId.value);
    }
    if (stil.present) {
      map['stil'] = Variable<String>(
        $StileTable.$converterstil.toSql(stil.value),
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
    return (StringBuffer('StileCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('projektId: $projektId, ')
          ..write('stil: $stil, ')
          ..write('geloeschtAm: $geloeschtAm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FelderTable extends Felder with TableInfo<$FelderTable, FeldZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FelderTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tabelleMeta = const VerificationMeta(
    'tabelle',
  );
  @override
  late final GeneratedColumn<String> tabelle = GeneratedColumn<String>(
    'tabelle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eintragMeta = const VerificationMeta(
    'eintrag',
  );
  @override
  late final GeneratedColumn<String> eintrag = GeneratedColumn<String>(
    'eintrag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _feldMeta = const VerificationMeta('feld');
  @override
  late final GeneratedColumn<String> feld = GeneratedColumn<String>(
    'feld',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wertMeta = const VerificationMeta('wert');
  @override
  late final GeneratedColumn<String> wert = GeneratedColumn<String>(
    'wert',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [tabelle, eintrag, feld, wert, hlc];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'felder';
  @override
  VerificationContext validateIntegrity(
    Insertable<FeldZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tabelle')) {
      context.handle(
        _tabelleMeta,
        tabelle.isAcceptableOrUnknown(data['tabelle']!, _tabelleMeta),
      );
    } else if (isInserting) {
      context.missing(_tabelleMeta);
    }
    if (data.containsKey('eintrag')) {
      context.handle(
        _eintragMeta,
        eintrag.isAcceptableOrUnknown(data['eintrag']!, _eintragMeta),
      );
    } else if (isInserting) {
      context.missing(_eintragMeta);
    }
    if (data.containsKey('feld')) {
      context.handle(
        _feldMeta,
        feld.isAcceptableOrUnknown(data['feld']!, _feldMeta),
      );
    } else if (isInserting) {
      context.missing(_feldMeta);
    }
    if (data.containsKey('wert')) {
      context.handle(
        _wertMeta,
        wert.isAcceptableOrUnknown(data['wert']!, _wertMeta),
      );
    } else if (isInserting) {
      context.missing(_wertMeta);
    }
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tabelle, eintrag, feld};
  @override
  FeldZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FeldZeile(
      tabelle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tabelle'],
      )!,
      eintrag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}eintrag'],
      )!,
      feld: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feld'],
      )!,
      wert: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wert'],
      )!,
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
    );
  }

  @override
  $FelderTable createAlias(String alias) {
    return $FelderTable(attachedDatabase, alias);
  }
}

class FeldZeile extends DataClass implements Insertable<FeldZeile> {
  final String tabelle;
  final String eintrag;
  final String feld;

  /// Wert als JSON.
  final String wert;

  /// Hybrid Logical Clock als sortierbarer Text.
  final String hlc;
  const FeldZeile({
    required this.tabelle,
    required this.eintrag,
    required this.feld,
    required this.wert,
    required this.hlc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tabelle'] = Variable<String>(tabelle);
    map['eintrag'] = Variable<String>(eintrag);
    map['feld'] = Variable<String>(feld);
    map['wert'] = Variable<String>(wert);
    map['hlc'] = Variable<String>(hlc);
    return map;
  }

  FelderCompanion toCompanion(bool nullToAbsent) {
    return FelderCompanion(
      tabelle: Value(tabelle),
      eintrag: Value(eintrag),
      feld: Value(feld),
      wert: Value(wert),
      hlc: Value(hlc),
    );
  }

  factory FeldZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FeldZeile(
      tabelle: serializer.fromJson<String>(json['tabelle']),
      eintrag: serializer.fromJson<String>(json['eintrag']),
      feld: serializer.fromJson<String>(json['feld']),
      wert: serializer.fromJson<String>(json['wert']),
      hlc: serializer.fromJson<String>(json['hlc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tabelle': serializer.toJson<String>(tabelle),
      'eintrag': serializer.toJson<String>(eintrag),
      'feld': serializer.toJson<String>(feld),
      'wert': serializer.toJson<String>(wert),
      'hlc': serializer.toJson<String>(hlc),
    };
  }

  FeldZeile copyWith({
    String? tabelle,
    String? eintrag,
    String? feld,
    String? wert,
    String? hlc,
  }) => FeldZeile(
    tabelle: tabelle ?? this.tabelle,
    eintrag: eintrag ?? this.eintrag,
    feld: feld ?? this.feld,
    wert: wert ?? this.wert,
    hlc: hlc ?? this.hlc,
  );
  FeldZeile copyWithCompanion(FelderCompanion data) {
    return FeldZeile(
      tabelle: data.tabelle.present ? data.tabelle.value : this.tabelle,
      eintrag: data.eintrag.present ? data.eintrag.value : this.eintrag,
      feld: data.feld.present ? data.feld.value : this.feld,
      wert: data.wert.present ? data.wert.value : this.wert,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FeldZeile(')
          ..write('tabelle: $tabelle, ')
          ..write('eintrag: $eintrag, ')
          ..write('feld: $feld, ')
          ..write('wert: $wert, ')
          ..write('hlc: $hlc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tabelle, eintrag, feld, wert, hlc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FeldZeile &&
          other.tabelle == this.tabelle &&
          other.eintrag == this.eintrag &&
          other.feld == this.feld &&
          other.wert == this.wert &&
          other.hlc == this.hlc);
}

class FelderCompanion extends UpdateCompanion<FeldZeile> {
  final Value<String> tabelle;
  final Value<String> eintrag;
  final Value<String> feld;
  final Value<String> wert;
  final Value<String> hlc;
  final Value<int> rowid;
  const FelderCompanion({
    this.tabelle = const Value.absent(),
    this.eintrag = const Value.absent(),
    this.feld = const Value.absent(),
    this.wert = const Value.absent(),
    this.hlc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FelderCompanion.insert({
    required String tabelle,
    required String eintrag,
    required String feld,
    required String wert,
    required String hlc,
    this.rowid = const Value.absent(),
  }) : tabelle = Value(tabelle),
       eintrag = Value(eintrag),
       feld = Value(feld),
       wert = Value(wert),
       hlc = Value(hlc);
  static Insertable<FeldZeile> custom({
    Expression<String>? tabelle,
    Expression<String>? eintrag,
    Expression<String>? feld,
    Expression<String>? wert,
    Expression<String>? hlc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tabelle != null) 'tabelle': tabelle,
      if (eintrag != null) 'eintrag': eintrag,
      if (feld != null) 'feld': feld,
      if (wert != null) 'wert': wert,
      if (hlc != null) 'hlc': hlc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FelderCompanion copyWith({
    Value<String>? tabelle,
    Value<String>? eintrag,
    Value<String>? feld,
    Value<String>? wert,
    Value<String>? hlc,
    Value<int>? rowid,
  }) {
    return FelderCompanion(
      tabelle: tabelle ?? this.tabelle,
      eintrag: eintrag ?? this.eintrag,
      feld: feld ?? this.feld,
      wert: wert ?? this.wert,
      hlc: hlc ?? this.hlc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tabelle.present) {
      map['tabelle'] = Variable<String>(tabelle.value);
    }
    if (eintrag.present) {
      map['eintrag'] = Variable<String>(eintrag.value);
    }
    if (feld.present) {
      map['feld'] = Variable<String>(feld.value);
    }
    if (wert.present) {
      map['wert'] = Variable<String>(wert.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FelderCompanion(')
          ..write('tabelle: $tabelle, ')
          ..write('eintrag: $eintrag, ')
          ..write('feld: $feld, ')
          ..write('wert: $wert, ')
          ..write('hlc: $hlc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AusgangTable extends Ausgang
    with TableInfo<$AusgangTable, AusgangZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AusgangTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nrMeta = const VerificationMeta('nr');
  @override
  late final GeneratedColumn<int> nr = GeneratedColumn<int>(
    'nr',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _aenderungMeta = const VerificationMeta(
    'aenderung',
  );
  @override
  late final GeneratedColumn<String> aenderung = GeneratedColumn<String>(
    'aenderung',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [nr, aenderung];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ausgang';
  @override
  VerificationContext validateIntegrity(
    Insertable<AusgangZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('nr')) {
      context.handle(_nrMeta, nr.isAcceptableOrUnknown(data['nr']!, _nrMeta));
    }
    if (data.containsKey('aenderung')) {
      context.handle(
        _aenderungMeta,
        aenderung.isAcceptableOrUnknown(data['aenderung']!, _aenderungMeta),
      );
    } else if (isInserting) {
      context.missing(_aenderungMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {nr};
  @override
  AusgangZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AusgangZeile(
      nr: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nr'],
      )!,
      aenderung: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aenderung'],
      )!,
    );
  }

  @override
  $AusgangTable createAlias(String alias) {
    return $AusgangTable(attachedDatabase, alias);
  }
}

class AusgangZeile extends DataClass implements Insertable<AusgangZeile> {
  final int nr;

  /// Die Änderung als JSON.
  final String aenderung;
  const AusgangZeile({required this.nr, required this.aenderung});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['nr'] = Variable<int>(nr);
    map['aenderung'] = Variable<String>(aenderung);
    return map;
  }

  AusgangCompanion toCompanion(bool nullToAbsent) {
    return AusgangCompanion(nr: Value(nr), aenderung: Value(aenderung));
  }

  factory AusgangZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AusgangZeile(
      nr: serializer.fromJson<int>(json['nr']),
      aenderung: serializer.fromJson<String>(json['aenderung']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nr': serializer.toJson<int>(nr),
      'aenderung': serializer.toJson<String>(aenderung),
    };
  }

  AusgangZeile copyWith({int? nr, String? aenderung}) =>
      AusgangZeile(nr: nr ?? this.nr, aenderung: aenderung ?? this.aenderung);
  AusgangZeile copyWithCompanion(AusgangCompanion data) {
    return AusgangZeile(
      nr: data.nr.present ? data.nr.value : this.nr,
      aenderung: data.aenderung.present ? data.aenderung.value : this.aenderung,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AusgangZeile(')
          ..write('nr: $nr, ')
          ..write('aenderung: $aenderung')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(nr, aenderung);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AusgangZeile &&
          other.nr == this.nr &&
          other.aenderung == this.aenderung);
}

class AusgangCompanion extends UpdateCompanion<AusgangZeile> {
  final Value<int> nr;
  final Value<String> aenderung;
  const AusgangCompanion({
    this.nr = const Value.absent(),
    this.aenderung = const Value.absent(),
  });
  AusgangCompanion.insert({
    this.nr = const Value.absent(),
    required String aenderung,
  }) : aenderung = Value(aenderung);
  static Insertable<AusgangZeile> custom({
    Expression<int>? nr,
    Expression<String>? aenderung,
  }) {
    return RawValuesInsertable({
      if (nr != null) 'nr': nr,
      if (aenderung != null) 'aenderung': aenderung,
    });
  }

  AusgangCompanion copyWith({Value<int>? nr, Value<String>? aenderung}) {
    return AusgangCompanion(
      nr: nr ?? this.nr,
      aenderung: aenderung ?? this.aenderung,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nr.present) {
      map['nr'] = Variable<int>(nr.value);
    }
    if (aenderung.present) {
      map['aenderung'] = Variable<String>(aenderung.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AusgangCompanion(')
          ..write('nr: $nr, ')
          ..write('aenderung: $aenderung')
          ..write(')'))
        .toString();
  }
}

class $SyncWerteTable extends SyncWerte
    with TableInfo<$SyncWerteTable, SyncWertZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncWerteTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _schluesselMeta = const VerificationMeta(
    'schluessel',
  );
  @override
  late final GeneratedColumn<String> schluessel = GeneratedColumn<String>(
    'schluessel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wertMeta = const VerificationMeta('wert');
  @override
  late final GeneratedColumn<String> wert = GeneratedColumn<String>(
    'wert',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [schluessel, wert];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_werte';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncWertZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('schluessel')) {
      context.handle(
        _schluesselMeta,
        schluessel.isAcceptableOrUnknown(data['schluessel']!, _schluesselMeta),
      );
    } else if (isInserting) {
      context.missing(_schluesselMeta);
    }
    if (data.containsKey('wert')) {
      context.handle(
        _wertMeta,
        wert.isAcceptableOrUnknown(data['wert']!, _wertMeta),
      );
    } else if (isInserting) {
      context.missing(_wertMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {schluessel};
  @override
  SyncWertZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncWertZeile(
      schluessel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schluessel'],
      )!,
      wert: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wert'],
      )!,
    );
  }

  @override
  $SyncWerteTable createAlias(String alias) {
    return $SyncWerteTable(attachedDatabase, alias);
  }
}

class SyncWertZeile extends DataClass implements Insertable<SyncWertZeile> {
  final String schluessel;
  final String wert;
  const SyncWertZeile({required this.schluessel, required this.wert});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['schluessel'] = Variable<String>(schluessel);
    map['wert'] = Variable<String>(wert);
    return map;
  }

  SyncWerteCompanion toCompanion(bool nullToAbsent) {
    return SyncWerteCompanion(schluessel: Value(schluessel), wert: Value(wert));
  }

  factory SyncWertZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncWertZeile(
      schluessel: serializer.fromJson<String>(json['schluessel']),
      wert: serializer.fromJson<String>(json['wert']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'schluessel': serializer.toJson<String>(schluessel),
      'wert': serializer.toJson<String>(wert),
    };
  }

  SyncWertZeile copyWith({String? schluessel, String? wert}) => SyncWertZeile(
    schluessel: schluessel ?? this.schluessel,
    wert: wert ?? this.wert,
  );
  SyncWertZeile copyWithCompanion(SyncWerteCompanion data) {
    return SyncWertZeile(
      schluessel: data.schluessel.present
          ? data.schluessel.value
          : this.schluessel,
      wert: data.wert.present ? data.wert.value : this.wert,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncWertZeile(')
          ..write('schluessel: $schluessel, ')
          ..write('wert: $wert')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(schluessel, wert);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncWertZeile &&
          other.schluessel == this.schluessel &&
          other.wert == this.wert);
}

class SyncWerteCompanion extends UpdateCompanion<SyncWertZeile> {
  final Value<String> schluessel;
  final Value<String> wert;
  final Value<int> rowid;
  const SyncWerteCompanion({
    this.schluessel = const Value.absent(),
    this.wert = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncWerteCompanion.insert({
    required String schluessel,
    required String wert,
    this.rowid = const Value.absent(),
  }) : schluessel = Value(schluessel),
       wert = Value(wert);
  static Insertable<SyncWertZeile> custom({
    Expression<String>? schluessel,
    Expression<String>? wert,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (schluessel != null) 'schluessel': schluessel,
      if (wert != null) 'wert': wert,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncWerteCompanion copyWith({
    Value<String>? schluessel,
    Value<String>? wert,
    Value<int>? rowid,
  }) {
    return SyncWerteCompanion(
      schluessel: schluessel ?? this.schluessel,
      wert: wert ?? this.wert,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (schluessel.present) {
      map['schluessel'] = Variable<String>(schluessel.value);
    }
    if (wert.present) {
      map['wert'] = Variable<String>(wert.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncWerteCompanion(')
          ..write('schluessel: $schluessel, ')
          ..write('wert: $wert, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FassungenTable extends Fassungen
    with TableInfo<$FassungenTable, FassungZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FassungenTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tabelleMeta = const VerificationMeta(
    'tabelle',
  );
  @override
  late final GeneratedColumn<String> tabelle = GeneratedColumn<String>(
    'tabelle',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eintragMeta = const VerificationMeta(
    'eintrag',
  );
  @override
  late final GeneratedColumn<String> eintrag = GeneratedColumn<String>(
    'eintrag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _basisMeta = const VerificationMeta('basis');
  @override
  late final GeneratedColumn<String> basis = GeneratedColumn<String>(
    'basis',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wertMeta = const VerificationMeta('wert');
  @override
  late final GeneratedColumn<String> wert = GeneratedColumn<String>(
    'wert',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [tabelle, eintrag, hlc, basis, wert];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fassungen';
  @override
  VerificationContext validateIntegrity(
    Insertable<FassungZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tabelle')) {
      context.handle(
        _tabelleMeta,
        tabelle.isAcceptableOrUnknown(data['tabelle']!, _tabelleMeta),
      );
    } else if (isInserting) {
      context.missing(_tabelleMeta);
    }
    if (data.containsKey('eintrag')) {
      context.handle(
        _eintragMeta,
        eintrag.isAcceptableOrUnknown(data['eintrag']!, _eintragMeta),
      );
    } else if (isInserting) {
      context.missing(_eintragMeta);
    }
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('basis')) {
      context.handle(
        _basisMeta,
        basis.isAcceptableOrUnknown(data['basis']!, _basisMeta),
      );
    } else if (isInserting) {
      context.missing(_basisMeta);
    }
    if (data.containsKey('wert')) {
      context.handle(
        _wertMeta,
        wert.isAcceptableOrUnknown(data['wert']!, _wertMeta),
      );
    } else if (isInserting) {
      context.missing(_wertMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tabelle, eintrag, hlc};
  @override
  FassungZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FassungZeile(
      tabelle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tabelle'],
      )!,
      eintrag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}eintrag'],
      )!,
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      basis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}basis'],
      )!,
      wert: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wert'],
      )!,
    );
  }

  @override
  $FassungenTable createAlias(String alias) {
    return $FassungenTable(attachedDatabase, alias);
  }
}

class FassungZeile extends DataClass implements Insertable<FassungZeile> {
  final String tabelle;
  final String eintrag;
  final String hlc;
  final String basis;
  final String wert;
  const FassungZeile({
    required this.tabelle,
    required this.eintrag,
    required this.hlc,
    required this.basis,
    required this.wert,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tabelle'] = Variable<String>(tabelle);
    map['eintrag'] = Variable<String>(eintrag);
    map['hlc'] = Variable<String>(hlc);
    map['basis'] = Variable<String>(basis);
    map['wert'] = Variable<String>(wert);
    return map;
  }

  FassungenCompanion toCompanion(bool nullToAbsent) {
    return FassungenCompanion(
      tabelle: Value(tabelle),
      eintrag: Value(eintrag),
      hlc: Value(hlc),
      basis: Value(basis),
      wert: Value(wert),
    );
  }

  factory FassungZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FassungZeile(
      tabelle: serializer.fromJson<String>(json['tabelle']),
      eintrag: serializer.fromJson<String>(json['eintrag']),
      hlc: serializer.fromJson<String>(json['hlc']),
      basis: serializer.fromJson<String>(json['basis']),
      wert: serializer.fromJson<String>(json['wert']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tabelle': serializer.toJson<String>(tabelle),
      'eintrag': serializer.toJson<String>(eintrag),
      'hlc': serializer.toJson<String>(hlc),
      'basis': serializer.toJson<String>(basis),
      'wert': serializer.toJson<String>(wert),
    };
  }

  FassungZeile copyWith({
    String? tabelle,
    String? eintrag,
    String? hlc,
    String? basis,
    String? wert,
  }) => FassungZeile(
    tabelle: tabelle ?? this.tabelle,
    eintrag: eintrag ?? this.eintrag,
    hlc: hlc ?? this.hlc,
    basis: basis ?? this.basis,
    wert: wert ?? this.wert,
  );
  FassungZeile copyWithCompanion(FassungenCompanion data) {
    return FassungZeile(
      tabelle: data.tabelle.present ? data.tabelle.value : this.tabelle,
      eintrag: data.eintrag.present ? data.eintrag.value : this.eintrag,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      basis: data.basis.present ? data.basis.value : this.basis,
      wert: data.wert.present ? data.wert.value : this.wert,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FassungZeile(')
          ..write('tabelle: $tabelle, ')
          ..write('eintrag: $eintrag, ')
          ..write('hlc: $hlc, ')
          ..write('basis: $basis, ')
          ..write('wert: $wert')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tabelle, eintrag, hlc, basis, wert);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FassungZeile &&
          other.tabelle == this.tabelle &&
          other.eintrag == this.eintrag &&
          other.hlc == this.hlc &&
          other.basis == this.basis &&
          other.wert == this.wert);
}

class FassungenCompanion extends UpdateCompanion<FassungZeile> {
  final Value<String> tabelle;
  final Value<String> eintrag;
  final Value<String> hlc;
  final Value<String> basis;
  final Value<String> wert;
  final Value<int> rowid;
  const FassungenCompanion({
    this.tabelle = const Value.absent(),
    this.eintrag = const Value.absent(),
    this.hlc = const Value.absent(),
    this.basis = const Value.absent(),
    this.wert = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FassungenCompanion.insert({
    required String tabelle,
    required String eintrag,
    required String hlc,
    required String basis,
    required String wert,
    this.rowid = const Value.absent(),
  }) : tabelle = Value(tabelle),
       eintrag = Value(eintrag),
       hlc = Value(hlc),
       basis = Value(basis),
       wert = Value(wert);
  static Insertable<FassungZeile> custom({
    Expression<String>? tabelle,
    Expression<String>? eintrag,
    Expression<String>? hlc,
    Expression<String>? basis,
    Expression<String>? wert,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tabelle != null) 'tabelle': tabelle,
      if (eintrag != null) 'eintrag': eintrag,
      if (hlc != null) 'hlc': hlc,
      if (basis != null) 'basis': basis,
      if (wert != null) 'wert': wert,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FassungenCompanion copyWith({
    Value<String>? tabelle,
    Value<String>? eintrag,
    Value<String>? hlc,
    Value<String>? basis,
    Value<String>? wert,
    Value<int>? rowid,
  }) {
    return FassungenCompanion(
      tabelle: tabelle ?? this.tabelle,
      eintrag: eintrag ?? this.eintrag,
      hlc: hlc ?? this.hlc,
      basis: basis ?? this.basis,
      wert: wert ?? this.wert,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tabelle.present) {
      map['tabelle'] = Variable<String>(tabelle.value);
    }
    if (eintrag.present) {
      map['eintrag'] = Variable<String>(eintrag.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (basis.present) {
      map['basis'] = Variable<String>(basis.value);
    }
    if (wert.present) {
      map['wert'] = Variable<String>(wert.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FassungenCompanion(')
          ..write('tabelle: $tabelle, ')
          ..write('eintrag: $eintrag, ')
          ..write('hlc: $hlc, ')
          ..write('basis: $basis, ')
          ..write('wert: $wert, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ErryDatenbank extends GeneratedDatabase {
  _$ErryDatenbank(QueryExecutor e) : super(e);
  $ErryDatenbankManager get managers => $ErryDatenbankManager(this);
  late final Suchindex suchindex = Suchindex(this);
  late final $ProjekteTable projekte = $ProjekteTable(this);
  late final Trigger sucheProjektNeu = Trigger(
    'CREATE TRIGGER suche_projekt_neu AFTER INSERT ON projekte BEGIN DELETE FROM suchindex WHERE art = \'projekt\' AND eintrag = new.id;INSERT INTO suchindex (art, eintrag, projekt, titel, inhalt) SELECT \'projekt\', new.id, new.id, new.name, coalesce(\'\', \'\') WHERE new.geloescht_am IS NULL;END',
    'suche_projekt_neu',
  );
  late final $SeitenTable seiten = $SeitenTable(this);
  late final $SeitenTexteTable seitenTexte = $SeitenTexteTable(this);
  late final $ElementeTable elemente = $ElementeTable(this);
  late final Trigger sucheSeiteNeu = Trigger(
    'CREATE TRIGGER suche_seite_neu AFTER INSERT ON seiten BEGIN DELETE FROM suchindex WHERE art = \'seite\' AND eintrag = new.id;INSERT INTO suchindex (art, eintrag, projekt, titel, inhalt) SELECT \'seite\', new.id, new.projekt_id, new.titel, coalesce((SELECT t.klartext FROM seiten_texte AS t WHERE t.id = new.id), \'\') || coalesce((SELECT \' \' || group_concat(e.inhalt || coalesce(\' \' || nullif(json_extract(e.stil, \'\$.titel\'), \'\'), \'\'), \' \') FROM elemente AS e WHERE e.seite_id = new.id AND e.geloescht_am IS NULL AND e.art <> \'form\' AND e.inhalt <> \'\'), \'\') WHERE new.geloescht_am IS NULL;END',
    'suche_seite_neu',
  );
  late final $AufgabenTable aufgaben = $AufgabenTable(this);
  late final Trigger sucheAufgabeNeu = Trigger(
    'CREATE TRIGGER suche_aufgabe_neu AFTER INSERT ON aufgaben BEGIN DELETE FROM suchindex WHERE art = \'aufgabe\' AND eintrag = new.id;INSERT INTO suchindex (art, eintrag, projekt, titel, inhalt) SELECT \'aufgabe\', new.id, new.projekt_id, new.titel, coalesce(new.notiz, \'\') WHERE new.geloescht_am IS NULL;END',
    'suche_aufgabe_neu',
  );
  late final Trigger sucheProjektGeaendert = Trigger(
    'CREATE TRIGGER suche_projekt_geaendert AFTER UPDATE ON projekte BEGIN DELETE FROM suchindex WHERE art = \'projekt\' AND eintrag = new.id;INSERT INTO suchindex (art, eintrag, projekt, titel, inhalt) SELECT \'projekt\', new.id, new.id, new.name, coalesce(\'\', \'\') WHERE new.geloescht_am IS NULL;END',
    'suche_projekt_geaendert',
  );
  late final Trigger sucheSeiteGeaendert = Trigger(
    'CREATE TRIGGER suche_seite_geaendert AFTER UPDATE ON seiten BEGIN DELETE FROM suchindex WHERE art = \'seite\' AND eintrag = new.id;INSERT INTO suchindex (art, eintrag, projekt, titel, inhalt) SELECT \'seite\', new.id, new.projekt_id, new.titel, coalesce((SELECT t.klartext FROM seiten_texte AS t WHERE t.id = new.id), \'\') || coalesce((SELECT \' \' || group_concat(e.inhalt || coalesce(\' \' || nullif(json_extract(e.stil, \'\$.titel\'), \'\'), \'\'), \' \') FROM elemente AS e WHERE e.seite_id = new.id AND e.geloescht_am IS NULL AND e.art <> \'form\' AND e.inhalt <> \'\'), \'\') WHERE new.geloescht_am IS NULL;END',
    'suche_seite_geaendert',
  );
  late final Trigger sucheAufgabeGeaendert = Trigger(
    'CREATE TRIGGER suche_aufgabe_geaendert AFTER UPDATE ON aufgaben BEGIN DELETE FROM suchindex WHERE art = \'aufgabe\' AND eintrag = new.id;INSERT INTO suchindex (art, eintrag, projekt, titel, inhalt) SELECT \'aufgabe\', new.id, new.projekt_id, new.titel, coalesce(new.notiz, \'\') WHERE new.geloescht_am IS NULL;END',
    'suche_aufgabe_geaendert',
  );
  late final Trigger sucheTextNeu = Trigger(
    'CREATE TRIGGER suche_text_neu AFTER INSERT ON seiten_texte BEGIN UPDATE suchindex SET inhalt = new.klartext WHERE art = \'seite\' AND eintrag = new.id;END',
    'suche_text_neu',
  );
  late final Trigger sucheTextGeaendert = Trigger(
    'CREATE TRIGGER suche_text_geaendert AFTER UPDATE ON seiten_texte BEGIN UPDATE suchindex SET inhalt = new.klartext WHERE art = \'seite\' AND eintrag = new.id;END',
    'suche_text_geaendert',
  );
  late final $EingaengeTable eingaenge = $EingaengeTable(this);
  late final Trigger sucheEingangNeu = Trigger(
    'CREATE TRIGGER suche_eingang_neu AFTER INSERT ON eingaenge BEGIN DELETE FROM suchindex WHERE art = \'eingang\' AND eintrag = new.id;INSERT INTO suchindex (art, eintrag, projekt, titel, inhalt) SELECT \'eingang\', new.id, \'\', coalesce(nullif(json_extract(new.angaben, \'\$.titel\'), \'\'), new.inhalt), new.notiz || \' \' || new.inhalt WHERE new.geloescht_am IS NULL AND new.einsortiert_am IS NULL;END',
    'suche_eingang_neu',
  );
  late final Trigger sucheEingangGeaendert = Trigger(
    'CREATE TRIGGER suche_eingang_geaendert AFTER UPDATE ON eingaenge BEGIN DELETE FROM suchindex WHERE art = \'eingang\' AND eintrag = new.id;INSERT INTO suchindex (art, eintrag, projekt, titel, inhalt) SELECT \'eingang\', new.id, \'\', coalesce(nullif(json_extract(new.angaben, \'\$.titel\'), \'\'), new.inhalt), new.notiz || \' \' || new.inhalt WHERE new.geloescht_am IS NULL AND new.einsortiert_am IS NULL;END',
    'suche_eingang_geaendert',
  );
  late final Trigger sucheElementNeu = Trigger(
    'CREATE TRIGGER suche_element_neu AFTER INSERT ON elemente BEGIN UPDATE suchindex SET inhalt = (SELECT coalesce((SELECT t.klartext FROM seiten_texte AS t WHERE t.id = new.seite_id), \'\') || coalesce((SELECT \' \' || group_concat(e.inhalt || coalesce(\' \' || nullif(json_extract(e.stil, \'\$.titel\'), \'\'), \'\'), \' \') FROM elemente AS e WHERE e.seite_id = new.seite_id AND e.geloescht_am IS NULL AND e.art <> \'form\' AND e.inhalt <> \'\'), \'\')) WHERE art = \'seite\' AND eintrag = new.seite_id;END',
    'suche_element_neu',
  );
  late final Trigger sucheElementGeaendert = Trigger(
    'CREATE TRIGGER suche_element_geaendert AFTER UPDATE OF inhalt, stil, geloescht_am, seite_id ON elemente BEGIN UPDATE suchindex SET inhalt = (SELECT coalesce((SELECT t.klartext FROM seiten_texte AS t WHERE t.id = new.seite_id), \'\') || coalesce((SELECT \' \' || group_concat(e.inhalt || coalesce(\' \' || nullif(json_extract(e.stil, \'\$.titel\'), \'\'), \'\'), \' \') FROM elemente AS e WHERE e.seite_id = new.seite_id AND e.geloescht_am IS NULL AND e.art <> \'form\' AND e.inhalt <> \'\'), \'\')) WHERE art = \'seite\' AND eintrag = new.seite_id;END',
    'suche_element_geaendert',
  );
  late final $BereicheTable bereiche = $BereicheTable(this);
  late final $KalenderRegelnTable kalenderRegeln = $KalenderRegelnTable(this);
  late final $TermineTable termine = $TermineTable(this);
  late final $StandardsTable standards = $StandardsTable(this);
  late final $StileTable stile = $StileTable(this);
  late final $FelderTable felder = $FelderTable(this);
  late final $AusgangTable ausgang = $AusgangTable(this);
  late final $SyncWerteTable syncWerte = $SyncWerteTable(this);
  late final $FassungenTable fassungen = $FassungenTable(this);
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
  late final Index termineStart = Index(
    'termine_start',
    'CREATE INDEX termine_start ON termine (start)',
  );
  late final Index elementeSeite = Index(
    'elemente_seite',
    'CREATE INDEX elemente_seite ON elemente (seite_id)',
  );
  late final Index felderEintrag = Index(
    'felder_eintrag',
    'CREATE INDEX felder_eintrag ON felder (tabelle, eintrag)',
  );
  Selectable<SuchtrefferResult> suchtreffer(String anfrage, int anzahl) {
    return customSelect(
      'SELECT art, eintrag, projekt, titel, snippet(suchindex, 4, char(1), char(2), \'…\', 10) AS ausschnitt FROM suchindex WHERE suchindex MATCH ?1 ORDER BY bm25(suchindex, 0.0, 0.0, 0.0, 10.0, 1.0) LIMIT ?2',
      variables: [Variable<String>(anfrage), Variable<int>(anzahl)],
      readsFrom: {this.suchindex},
    ).map(
      (QueryRow row) => SuchtrefferResult(
        art: row.read<String>('art'),
        eintrag: row.read<String>('eintrag'),
        projekt: row.read<String>('projekt'),
        titel: row.read<String>('titel'),
        ausschnitt: row.readNullable<String>('ausschnitt'),
      ),
    );
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    suchindex,
    projekte,
    sucheProjektNeu,
    seiten,
    seitenTexte,
    elemente,
    sucheSeiteNeu,
    aufgaben,
    sucheAufgabeNeu,
    sucheProjektGeaendert,
    sucheSeiteGeaendert,
    sucheAufgabeGeaendert,
    sucheTextNeu,
    sucheTextGeaendert,
    eingaenge,
    sucheEingangNeu,
    sucheEingangGeaendert,
    sucheElementNeu,
    sucheElementGeaendert,
    bereiche,
    kalenderRegeln,
    termine,
    standards,
    stile,
    felder,
    ausgang,
    syncWerte,
    fassungen,
    projekteBereich,
    seitenProjekt,
    aufgabenProjekt,
    aufgabenFaellig,
    aufgabenGeplant,
    regelnProjekt,
    termineStart,
    elementeSeite,
    felderEintrag,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projekte',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('suchindex', kind: UpdateKind.delete),
        TableUpdate('suchindex', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'seiten',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('suchindex', kind: UpdateKind.delete),
        TableUpdate('suchindex', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'aufgaben',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('suchindex', kind: UpdateKind.delete),
        TableUpdate('suchindex', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projekte',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('suchindex', kind: UpdateKind.delete),
        TableUpdate('suchindex', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'seiten',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('suchindex', kind: UpdateKind.delete),
        TableUpdate('suchindex', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'aufgaben',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('suchindex', kind: UpdateKind.delete),
        TableUpdate('suchindex', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'seiten_texte',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('suchindex', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'seiten_texte',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('suchindex', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'eingaenge',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [
        TableUpdate('suchindex', kind: UpdateKind.delete),
        TableUpdate('suchindex', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'eingaenge',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('suchindex', kind: UpdateKind.delete),
        TableUpdate('suchindex', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'elemente',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('suchindex', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'elemente',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('suchindex', kind: UpdateKind.update)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $SuchindexCreateCompanionBuilder = SuchindexCompanion Function({
  required String art,
  required String eintrag,
  required String projekt,
  required String titel,
  required String inhalt,
  Value<int> rowid,
});
typedef $SuchindexUpdateCompanionBuilder = SuchindexCompanion Function({
  Value<String> art,
  Value<String> eintrag,
  Value<String> projekt,
  Value<String> titel,
  Value<String> inhalt,
  Value<int> rowid,
});

class $SuchindexFilterComposer extends Composer<_$ErryDatenbank, Suchindex> {
  $SuchindexFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get art => $composableBuilder(
    column: $table.art,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eintrag => $composableBuilder(
    column: $table.eintrag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projekt => $composableBuilder(
    column: $table.projekt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titel => $composableBuilder(
    column: $table.titel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inhalt => $composableBuilder(
    column: $table.inhalt,
    builder: (column) => ColumnFilters(column),
  );
}

class $SuchindexOrderingComposer extends Composer<_$ErryDatenbank, Suchindex> {
  $SuchindexOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get art => $composableBuilder(
    column: $table.art,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eintrag => $composableBuilder(
    column: $table.eintrag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projekt => $composableBuilder(
    column: $table.projekt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titel => $composableBuilder(
    column: $table.titel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inhalt => $composableBuilder(
    column: $table.inhalt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SuchindexAnnotationComposer
    extends Composer<_$ErryDatenbank, Suchindex> {
  $SuchindexAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get art =>
      $composableBuilder(column: $table.art, builder: (column) => column);

  GeneratedColumn<String> get eintrag =>
      $composableBuilder(column: $table.eintrag, builder: (column) => column);

  GeneratedColumn<String> get projekt =>
      $composableBuilder(column: $table.projekt, builder: (column) => column);

  GeneratedColumn<String> get titel =>
      $composableBuilder(column: $table.titel, builder: (column) => column);

  GeneratedColumn<String> get inhalt =>
      $composableBuilder(column: $table.inhalt, builder: (column) => column);
}

class $SuchindexTableManager
    extends
        RootTableManager<
          _$ErryDatenbank,
          Suchindex,
          SuchindexData,
          $SuchindexFilterComposer,
          $SuchindexOrderingComposer,
          $SuchindexAnnotationComposer,
          $SuchindexCreateCompanionBuilder,
          $SuchindexUpdateCompanionBuilder,
          (
            SuchindexData,
            BaseReferences<_$ErryDatenbank, Suchindex, SuchindexData>,
          ),
          SuchindexData,
          PrefetchHooks Function()
        > {
  $SuchindexTableManager(_$ErryDatenbank db, Suchindex table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SuchindexFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SuchindexOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SuchindexAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> art = const Value.absent(),
                Value<String> eintrag = const Value.absent(),
                Value<String> projekt = const Value.absent(),
                Value<String> titel = const Value.absent(),
                Value<String> inhalt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SuchindexCompanion(
                art: art,
                eintrag: eintrag,
                projekt: projekt,
                titel: titel,
                inhalt: inhalt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String art,
                required String eintrag,
                required String projekt,
                required String titel,
                required String inhalt,
                Value<int> rowid = const Value.absent(),
              }) => SuchindexCompanion.insert(
                art: art,
                eintrag: eintrag,
                projekt: projekt,
                titel: titel,
                inhalt: inhalt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Suchindex, SuchindexData>(table),
                  BaseReferences<_$ErryDatenbank, Suchindex, SuchindexData>(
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

typedef $SuchindexProcessedTableManager =
    ProcessedTableManager<
      _$ErryDatenbank,
      Suchindex,
      SuchindexData,
      $SuchindexFilterComposer,
      $SuchindexOrderingComposer,
      $SuchindexAnnotationComposer,
      $SuchindexCreateCompanionBuilder,
      $SuchindexUpdateCompanionBuilder,
      (
        SuchindexData,
        BaseReferences<_$ErryDatenbank, Suchindex, SuchindexData>,
      ),
      SuchindexData,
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
typedef $$SeitenTexteTableCreateCompanionBuilder =
    SeitenTexteCompanion Function({
      required String id,
      required String hlc,
      required String klartext,
      Value<int> rowid,
    });
typedef $$SeitenTexteTableUpdateCompanionBuilder =
    SeitenTexteCompanion Function({
      Value<String> id,
      Value<String> hlc,
      Value<String> klartext,
      Value<int> rowid,
    });

class $$SeitenTexteTableFilterComposer
    extends Composer<_$ErryDatenbank, $SeitenTexteTable> {
  $$SeitenTexteTableFilterComposer({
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

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get klartext => $composableBuilder(
    column: $table.klartext,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SeitenTexteTableOrderingComposer
    extends Composer<_$ErryDatenbank, $SeitenTexteTable> {
  $$SeitenTexteTableOrderingComposer({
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

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get klartext => $composableBuilder(
    column: $table.klartext,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SeitenTexteTableAnnotationComposer
    extends Composer<_$ErryDatenbank, $SeitenTexteTable> {
  $$SeitenTexteTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get klartext =>
      $composableBuilder(column: $table.klartext, builder: (column) => column);
}

class $$SeitenTexteTableTableManager
    extends
        RootTableManager<
          _$ErryDatenbank,
          $SeitenTexteTable,
          SeitenTextZeile,
          $$SeitenTexteTableFilterComposer,
          $$SeitenTexteTableOrderingComposer,
          $$SeitenTexteTableAnnotationComposer,
          $$SeitenTexteTableCreateCompanionBuilder,
          $$SeitenTexteTableUpdateCompanionBuilder,
          (
            SeitenTextZeile,
            BaseReferences<_$ErryDatenbank, $SeitenTexteTable, SeitenTextZeile>,
          ),
          SeitenTextZeile,
          PrefetchHooks Function()
        > {
  $$SeitenTexteTableTableManager(_$ErryDatenbank db, $SeitenTexteTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeitenTexteTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeitenTexteTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeitenTexteTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> klartext = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeitenTexteCompanion(
                id: id,
                hlc: hlc,
                klartext: klartext,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String hlc,
                required String klartext,
                Value<int> rowid = const Value.absent(),
              }) => SeitenTexteCompanion.insert(
                id: id,
                hlc: hlc,
                klartext: klartext,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SeitenTexteTable, SeitenTextZeile>(table),
                  BaseReferences<
                    _$ErryDatenbank,
                    $SeitenTexteTable,
                    SeitenTextZeile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SeitenTexteTableProcessedTableManager =
    ProcessedTableManager<
      _$ErryDatenbank,
      $SeitenTexteTable,
      SeitenTextZeile,
      $$SeitenTexteTableFilterComposer,
      $$SeitenTexteTableOrderingComposer,
      $$SeitenTexteTableAnnotationComposer,
      $$SeitenTexteTableCreateCompanionBuilder,
      $$SeitenTexteTableUpdateCompanionBuilder,
      (
        SeitenTextZeile,
        BaseReferences<_$ErryDatenbank, $SeitenTexteTable, SeitenTextZeile>,
      ),
      SeitenTextZeile,
      PrefetchHooks Function()
    >;
typedef $$ElementeTableCreateCompanionBuilder = ElementeCompanion Function({
  required String id,
  required String seiteId,
  required String art,
  required double x,
  required double y,
  required double breite,
  required double hoehe,
  Value<double> drehung,
  required String reihenfolge,
  Value<String> inhalt,
  Value<String?> datei,
  Value<Map<String, Object?>> stil,
  Value<DateTime?> geloeschtAm,
  Value<String?> elternId,
  Value<String?> ebeneId,
  Value<String?> stilId,
  Value<int> rowid,
});
typedef $$ElementeTableUpdateCompanionBuilder = ElementeCompanion Function({
  Value<String> id,
  Value<String> seiteId,
  Value<String> art,
  Value<double> x,
  Value<double> y,
  Value<double> breite,
  Value<double> hoehe,
  Value<double> drehung,
  Value<String> reihenfolge,
  Value<String> inhalt,
  Value<String?> datei,
  Value<Map<String, Object?>> stil,
  Value<DateTime?> geloeschtAm,
  Value<String?> elternId,
  Value<String?> ebeneId,
  Value<String?> stilId,
  Value<int> rowid,
});

class $$ElementeTableFilterComposer
    extends Composer<_$ErryDatenbank, $ElementeTable> {
  $$ElementeTableFilterComposer({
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

  ColumnFilters<String> get seiteId => $composableBuilder(
    column: $table.seiteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get art => $composableBuilder(
    column: $table.art,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get breite => $composableBuilder(
    column: $table.breite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hoehe => $composableBuilder(
    column: $table.hoehe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get drehung => $composableBuilder(
    column: $table.drehung,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reihenfolge => $composableBuilder(
    column: $table.reihenfolge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inhalt => $composableBuilder(
    column: $table.inhalt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datei => $composableBuilder(
    column: $table.datei,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>,
    Map<String, Object>,
    String
  >
  get stil => $composableBuilder(
    column: $table.stil,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get elternId => $composableBuilder(
    column: $table.elternId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ebeneId => $composableBuilder(
    column: $table.ebeneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stilId => $composableBuilder(
    column: $table.stilId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ElementeTableOrderingComposer
    extends Composer<_$ErryDatenbank, $ElementeTable> {
  $$ElementeTableOrderingComposer({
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

  ColumnOrderings<String> get seiteId => $composableBuilder(
    column: $table.seiteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get art => $composableBuilder(
    column: $table.art,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get breite => $composableBuilder(
    column: $table.breite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hoehe => $composableBuilder(
    column: $table.hoehe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get drehung => $composableBuilder(
    column: $table.drehung,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reihenfolge => $composableBuilder(
    column: $table.reihenfolge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inhalt => $composableBuilder(
    column: $table.inhalt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datei => $composableBuilder(
    column: $table.datei,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stil => $composableBuilder(
    column: $table.stil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get elternId => $composableBuilder(
    column: $table.elternId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ebeneId => $composableBuilder(
    column: $table.ebeneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stilId => $composableBuilder(
    column: $table.stilId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ElementeTableAnnotationComposer
    extends Composer<_$ErryDatenbank, $ElementeTable> {
  $$ElementeTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get seiteId =>
      $composableBuilder(column: $table.seiteId, builder: (column) => column);

  GeneratedColumn<String> get art =>
      $composableBuilder(column: $table.art, builder: (column) => column);

  GeneratedColumn<double> get x =>
      $composableBuilder(column: $table.x, builder: (column) => column);

  GeneratedColumn<double> get y =>
      $composableBuilder(column: $table.y, builder: (column) => column);

  GeneratedColumn<double> get breite =>
      $composableBuilder(column: $table.breite, builder: (column) => column);

  GeneratedColumn<double> get hoehe =>
      $composableBuilder(column: $table.hoehe, builder: (column) => column);

  GeneratedColumn<double> get drehung =>
      $composableBuilder(column: $table.drehung, builder: (column) => column);

  GeneratedColumn<String> get reihenfolge => $composableBuilder(
    column: $table.reihenfolge,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inhalt =>
      $composableBuilder(column: $table.inhalt, builder: (column) => column);

  GeneratedColumn<String> get datei =>
      $composableBuilder(column: $table.datei, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>, String> get stil =>
      $composableBuilder(column: $table.stil, builder: (column) => column);

  GeneratedColumn<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get elternId =>
      $composableBuilder(column: $table.elternId, builder: (column) => column);

  GeneratedColumn<String> get ebeneId =>
      $composableBuilder(column: $table.ebeneId, builder: (column) => column);

  GeneratedColumn<String> get stilId =>
      $composableBuilder(column: $table.stilId, builder: (column) => column);
}

class $$ElementeTableTableManager
    extends
        RootTableManager<
          _$ErryDatenbank,
          $ElementeTable,
          ElementZeile,
          $$ElementeTableFilterComposer,
          $$ElementeTableOrderingComposer,
          $$ElementeTableAnnotationComposer,
          $$ElementeTableCreateCompanionBuilder,
          $$ElementeTableUpdateCompanionBuilder,
          (
            ElementZeile,
            BaseReferences<_$ErryDatenbank, $ElementeTable, ElementZeile>,
          ),
          ElementZeile,
          PrefetchHooks Function()
        > {
  $$ElementeTableTableManager(_$ErryDatenbank db, $ElementeTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ElementeTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ElementeTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ElementeTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> seiteId = const Value.absent(),
                Value<String> art = const Value.absent(),
                Value<double> x = const Value.absent(),
                Value<double> y = const Value.absent(),
                Value<double> breite = const Value.absent(),
                Value<double> hoehe = const Value.absent(),
                Value<double> drehung = const Value.absent(),
                Value<String> reihenfolge = const Value.absent(),
                Value<String> inhalt = const Value.absent(),
                Value<String?> datei = const Value.absent(),
                Value<Map<String, Object?>> stil = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<String?> elternId = const Value.absent(),
                Value<String?> ebeneId = const Value.absent(),
                Value<String?> stilId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ElementeCompanion(
                id: id,
                seiteId: seiteId,
                art: art,
                x: x,
                y: y,
                breite: breite,
                hoehe: hoehe,
                drehung: drehung,
                reihenfolge: reihenfolge,
                inhalt: inhalt,
                datei: datei,
                stil: stil,
                geloeschtAm: geloeschtAm,
                elternId: elternId,
                ebeneId: ebeneId,
                stilId: stilId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String seiteId,
                required String art,
                required double x,
                required double y,
                required double breite,
                required double hoehe,
                Value<double> drehung = const Value.absent(),
                required String reihenfolge,
                Value<String> inhalt = const Value.absent(),
                Value<String?> datei = const Value.absent(),
                Value<Map<String, Object?>> stil = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<String?> elternId = const Value.absent(),
                Value<String?> ebeneId = const Value.absent(),
                Value<String?> stilId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ElementeCompanion.insert(
                id: id,
                seiteId: seiteId,
                art: art,
                x: x,
                y: y,
                breite: breite,
                hoehe: hoehe,
                drehung: drehung,
                reihenfolge: reihenfolge,
                inhalt: inhalt,
                datei: datei,
                stil: stil,
                geloeschtAm: geloeschtAm,
                elternId: elternId,
                ebeneId: ebeneId,
                stilId: stilId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ElementeTable, ElementZeile>(table),
                  BaseReferences<_$ErryDatenbank, $ElementeTable, ElementZeile>(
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

typedef $$ElementeTableProcessedTableManager =
    ProcessedTableManager<
      _$ErryDatenbank,
      $ElementeTable,
      ElementZeile,
      $$ElementeTableFilterComposer,
      $$ElementeTableOrderingComposer,
      $$ElementeTableAnnotationComposer,
      $$ElementeTableCreateCompanionBuilder,
      $$ElementeTableUpdateCompanionBuilder,
      (
        ElementZeile,
        BaseReferences<_$ErryDatenbank, $ElementeTable, ElementZeile>,
      ),
      ElementZeile,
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
typedef $$EingaengeTableCreateCompanionBuilder = EingaengeCompanion Function({
  required String id,
  required String art,
  required String inhalt,
  Value<String?> datei,
  Value<String> notiz,
  Value<Map<String, Object?>> angaben,
  required DateTime erstelltAm,
  Value<DateTime?> einsortiertAm,
  Value<DateTime?> geloeschtAm,
  Value<int> rowid,
});
typedef $$EingaengeTableUpdateCompanionBuilder = EingaengeCompanion Function({
  Value<String> id,
  Value<String> art,
  Value<String> inhalt,
  Value<String?> datei,
  Value<String> notiz,
  Value<Map<String, Object?>> angaben,
  Value<DateTime> erstelltAm,
  Value<DateTime?> einsortiertAm,
  Value<DateTime?> geloeschtAm,
  Value<int> rowid,
});

class $$EingaengeTableFilterComposer
    extends Composer<_$ErryDatenbank, $EingaengeTable> {
  $$EingaengeTableFilterComposer({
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

  ColumnFilters<String> get art => $composableBuilder(
    column: $table.art,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inhalt => $composableBuilder(
    column: $table.inhalt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datei => $composableBuilder(
    column: $table.datei,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notiz => $composableBuilder(
    column: $table.notiz,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>,
    Map<String, Object>,
    String
  >
  get angaben => $composableBuilder(
    column: $table.angaben,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get erstelltAm => $composableBuilder(
    column: $table.erstelltAm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get einsortiertAm => $composableBuilder(
    column: $table.einsortiertAm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EingaengeTableOrderingComposer
    extends Composer<_$ErryDatenbank, $EingaengeTable> {
  $$EingaengeTableOrderingComposer({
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

  ColumnOrderings<String> get art => $composableBuilder(
    column: $table.art,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inhalt => $composableBuilder(
    column: $table.inhalt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datei => $composableBuilder(
    column: $table.datei,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notiz => $composableBuilder(
    column: $table.notiz,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get angaben => $composableBuilder(
    column: $table.angaben,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get erstelltAm => $composableBuilder(
    column: $table.erstelltAm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get einsortiertAm => $composableBuilder(
    column: $table.einsortiertAm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EingaengeTableAnnotationComposer
    extends Composer<_$ErryDatenbank, $EingaengeTable> {
  $$EingaengeTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get art =>
      $composableBuilder(column: $table.art, builder: (column) => column);

  GeneratedColumn<String> get inhalt =>
      $composableBuilder(column: $table.inhalt, builder: (column) => column);

  GeneratedColumn<String> get datei =>
      $composableBuilder(column: $table.datei, builder: (column) => column);

  GeneratedColumn<String> get notiz =>
      $composableBuilder(column: $table.notiz, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>, String> get angaben =>
      $composableBuilder(column: $table.angaben, builder: (column) => column);

  GeneratedColumn<DateTime> get erstelltAm => $composableBuilder(
    column: $table.erstelltAm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get einsortiertAm => $composableBuilder(
    column: $table.einsortiertAm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => column,
  );
}

class $$EingaengeTableTableManager
    extends
        RootTableManager<
          _$ErryDatenbank,
          $EingaengeTable,
          EingangZeile,
          $$EingaengeTableFilterComposer,
          $$EingaengeTableOrderingComposer,
          $$EingaengeTableAnnotationComposer,
          $$EingaengeTableCreateCompanionBuilder,
          $$EingaengeTableUpdateCompanionBuilder,
          (
            EingangZeile,
            BaseReferences<_$ErryDatenbank, $EingaengeTable, EingangZeile>,
          ),
          EingangZeile,
          PrefetchHooks Function()
        > {
  $$EingaengeTableTableManager(_$ErryDatenbank db, $EingaengeTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EingaengeTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EingaengeTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EingaengeTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> art = const Value.absent(),
                Value<String> inhalt = const Value.absent(),
                Value<String?> datei = const Value.absent(),
                Value<String> notiz = const Value.absent(),
                Value<Map<String, Object?>> angaben = const Value.absent(),
                Value<DateTime> erstelltAm = const Value.absent(),
                Value<DateTime?> einsortiertAm = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EingaengeCompanion(
                id: id,
                art: art,
                inhalt: inhalt,
                datei: datei,
                notiz: notiz,
                angaben: angaben,
                erstelltAm: erstelltAm,
                einsortiertAm: einsortiertAm,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String art,
                required String inhalt,
                Value<String?> datei = const Value.absent(),
                Value<String> notiz = const Value.absent(),
                Value<Map<String, Object?>> angaben = const Value.absent(),
                required DateTime erstelltAm,
                Value<DateTime?> einsortiertAm = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EingaengeCompanion.insert(
                id: id,
                art: art,
                inhalt: inhalt,
                datei: datei,
                notiz: notiz,
                angaben: angaben,
                erstelltAm: erstelltAm,
                einsortiertAm: einsortiertAm,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EingaengeTable, EingangZeile>(table),
                  BaseReferences<
                    _$ErryDatenbank,
                    $EingaengeTable,
                    EingangZeile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EingaengeTableProcessedTableManager =
    ProcessedTableManager<
      _$ErryDatenbank,
      $EingaengeTable,
      EingangZeile,
      $$EingaengeTableFilterComposer,
      $$EingaengeTableOrderingComposer,
      $$EingaengeTableAnnotationComposer,
      $$EingaengeTableCreateCompanionBuilder,
      $$EingaengeTableUpdateCompanionBuilder,
      (
        EingangZeile,
        BaseReferences<_$ErryDatenbank, $EingaengeTable, EingangZeile>,
      ),
      EingangZeile,
      PrefetchHooks Function()
    >;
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
typedef $$KalenderRegelnTableCreateCompanionBuilder =
    KalenderRegelnCompanion Function({
      required String id,
      required String projektId,
      Value<String?> kalender,
      Value<List<String>> stichworte,
      Value<String?> terminId,
      Value<DateTime?> geloeschtAm,
      Value<int> rowid,
    });
typedef $$KalenderRegelnTableUpdateCompanionBuilder =
    KalenderRegelnCompanion Function({
      Value<String> id,
      Value<String> projektId,
      Value<String?> kalender,
      Value<List<String>> stichworte,
      Value<String?> terminId,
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

  ColumnFilters<String> get terminId => $composableBuilder(
    column: $table.terminId,
    builder: (column) => ColumnFilters(column),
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

  ColumnOrderings<String> get terminId => $composableBuilder(
    column: $table.terminId,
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

  GeneratedColumn<String> get terminId =>
      $composableBuilder(column: $table.terminId, builder: (column) => column);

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
                Value<String?> terminId = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KalenderRegelnCompanion(
                id: id,
                projektId: projektId,
                kalender: kalender,
                stichworte: stichworte,
                terminId: terminId,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projektId,
                Value<String?> kalender = const Value.absent(),
                Value<List<String>> stichworte = const Value.absent(),
                Value<String?> terminId = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KalenderRegelnCompanion.insert(
                id: id,
                projektId: projektId,
                kalender: kalender,
                stichworte: stichworte,
                terminId: terminId,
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
typedef $$TermineTableCreateCompanionBuilder = TermineCompanion Function({
  required String id,
  required String titel,
  required DateTime start,
  required DateTime ende,
  Value<bool> ganztaegig,
  Value<String> ort,
  Value<String> kalender,
  Value<String> farbe,
  Value<DateTime?> geloeschtAm,
  Value<int> rowid,
});
typedef $$TermineTableUpdateCompanionBuilder = TermineCompanion Function({
  Value<String> id,
  Value<String> titel,
  Value<DateTime> start,
  Value<DateTime> ende,
  Value<bool> ganztaegig,
  Value<String> ort,
  Value<String> kalender,
  Value<String> farbe,
  Value<DateTime?> geloeschtAm,
  Value<int> rowid,
});

class $$TermineTableFilterComposer
    extends Composer<_$ErryDatenbank, $TermineTable> {
  $$TermineTableFilterComposer({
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

  ColumnFilters<String> get titel => $composableBuilder(
    column: $table.titel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ende => $composableBuilder(
    column: $table.ende,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ganztaegig => $composableBuilder(
    column: $table.ganztaegig,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ort => $composableBuilder(
    column: $table.ort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kalender => $composableBuilder(
    column: $table.kalender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get farbe => $composableBuilder(
    column: $table.farbe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TermineTableOrderingComposer
    extends Composer<_$ErryDatenbank, $TermineTable> {
  $$TermineTableOrderingComposer({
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

  ColumnOrderings<String> get titel => $composableBuilder(
    column: $table.titel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ende => $composableBuilder(
    column: $table.ende,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ganztaegig => $composableBuilder(
    column: $table.ganztaegig,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ort => $composableBuilder(
    column: $table.ort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kalender => $composableBuilder(
    column: $table.kalender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get farbe => $composableBuilder(
    column: $table.farbe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TermineTableAnnotationComposer
    extends Composer<_$ErryDatenbank, $TermineTable> {
  $$TermineTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get titel =>
      $composableBuilder(column: $table.titel, builder: (column) => column);

  GeneratedColumn<DateTime> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<DateTime> get ende =>
      $composableBuilder(column: $table.ende, builder: (column) => column);

  GeneratedColumn<bool> get ganztaegig => $composableBuilder(
    column: $table.ganztaegig,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ort =>
      $composableBuilder(column: $table.ort, builder: (column) => column);

  GeneratedColumn<String> get kalender =>
      $composableBuilder(column: $table.kalender, builder: (column) => column);

  GeneratedColumn<String> get farbe =>
      $composableBuilder(column: $table.farbe, builder: (column) => column);

  GeneratedColumn<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => column,
  );
}

class $$TermineTableTableManager
    extends
        RootTableManager<
          _$ErryDatenbank,
          $TermineTable,
          TerminZeile,
          $$TermineTableFilterComposer,
          $$TermineTableOrderingComposer,
          $$TermineTableAnnotationComposer,
          $$TermineTableCreateCompanionBuilder,
          $$TermineTableUpdateCompanionBuilder,
          (
            TerminZeile,
            BaseReferences<_$ErryDatenbank, $TermineTable, TerminZeile>,
          ),
          TerminZeile,
          PrefetchHooks Function()
        > {
  $$TermineTableTableManager(_$ErryDatenbank db, $TermineTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TermineTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TermineTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TermineTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> titel = const Value.absent(),
                Value<DateTime> start = const Value.absent(),
                Value<DateTime> ende = const Value.absent(),
                Value<bool> ganztaegig = const Value.absent(),
                Value<String> ort = const Value.absent(),
                Value<String> kalender = const Value.absent(),
                Value<String> farbe = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TermineCompanion(
                id: id,
                titel: titel,
                start: start,
                ende: ende,
                ganztaegig: ganztaegig,
                ort: ort,
                kalender: kalender,
                farbe: farbe,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String titel,
                required DateTime start,
                required DateTime ende,
                Value<bool> ganztaegig = const Value.absent(),
                Value<String> ort = const Value.absent(),
                Value<String> kalender = const Value.absent(),
                Value<String> farbe = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TermineCompanion.insert(
                id: id,
                titel: titel,
                start: start,
                ende: ende,
                ganztaegig: ganztaegig,
                ort: ort,
                kalender: kalender,
                farbe: farbe,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TermineTable, TerminZeile>(table),
                  BaseReferences<_$ErryDatenbank, $TermineTable, TerminZeile>(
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

typedef $$TermineTableProcessedTableManager =
    ProcessedTableManager<
      _$ErryDatenbank,
      $TermineTable,
      TerminZeile,
      $$TermineTableFilterComposer,
      $$TermineTableOrderingComposer,
      $$TermineTableAnnotationComposer,
      $$TermineTableCreateCompanionBuilder,
      $$TermineTableUpdateCompanionBuilder,
      (
        TerminZeile,
        BaseReferences<_$ErryDatenbank, $TermineTable, TerminZeile>,
      ),
      TerminZeile,
      PrefetchHooks Function()
    >;
typedef $$StandardsTableCreateCompanionBuilder = StandardsCompanion Function({
  required String id,
  required String art,
  Value<String?> projektId,
  Value<Map<String, Object?>> stil,
  Value<int> rowid,
});
typedef $$StandardsTableUpdateCompanionBuilder = StandardsCompanion Function({
  Value<String> id,
  Value<String> art,
  Value<String?> projektId,
  Value<Map<String, Object?>> stil,
  Value<int> rowid,
});

class $$StandardsTableFilterComposer
    extends Composer<_$ErryDatenbank, $StandardsTable> {
  $$StandardsTableFilterComposer({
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

  ColumnFilters<String> get art => $composableBuilder(
    column: $table.art,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get projektId => $composableBuilder(
    column: $table.projektId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>,
    Map<String, Object>,
    String
  >
  get stil => $composableBuilder(
    column: $table.stil,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$StandardsTableOrderingComposer
    extends Composer<_$ErryDatenbank, $StandardsTable> {
  $$StandardsTableOrderingComposer({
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

  ColumnOrderings<String> get art => $composableBuilder(
    column: $table.art,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projektId => $composableBuilder(
    column: $table.projektId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stil => $composableBuilder(
    column: $table.stil,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StandardsTableAnnotationComposer
    extends Composer<_$ErryDatenbank, $StandardsTable> {
  $$StandardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get art =>
      $composableBuilder(column: $table.art, builder: (column) => column);

  GeneratedColumn<String> get projektId =>
      $composableBuilder(column: $table.projektId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>, String> get stil =>
      $composableBuilder(column: $table.stil, builder: (column) => column);
}

class $$StandardsTableTableManager
    extends
        RootTableManager<
          _$ErryDatenbank,
          $StandardsTable,
          StandardZeile,
          $$StandardsTableFilterComposer,
          $$StandardsTableOrderingComposer,
          $$StandardsTableAnnotationComposer,
          $$StandardsTableCreateCompanionBuilder,
          $$StandardsTableUpdateCompanionBuilder,
          (
            StandardZeile,
            BaseReferences<_$ErryDatenbank, $StandardsTable, StandardZeile>,
          ),
          StandardZeile,
          PrefetchHooks Function()
        > {
  $$StandardsTableTableManager(_$ErryDatenbank db, $StandardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StandardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StandardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StandardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> art = const Value.absent(),
                Value<String?> projektId = const Value.absent(),
                Value<Map<String, Object?>> stil = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StandardsCompanion(
                id: id,
                art: art,
                projektId: projektId,
                stil: stil,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String art,
                Value<String?> projektId = const Value.absent(),
                Value<Map<String, Object?>> stil = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StandardsCompanion.insert(
                id: id,
                art: art,
                projektId: projektId,
                stil: stil,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StandardsTable, StandardZeile>(table),
                  BaseReferences<
                    _$ErryDatenbank,
                    $StandardsTable,
                    StandardZeile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StandardsTableProcessedTableManager =
    ProcessedTableManager<
      _$ErryDatenbank,
      $StandardsTable,
      StandardZeile,
      $$StandardsTableFilterComposer,
      $$StandardsTableOrderingComposer,
      $$StandardsTableAnnotationComposer,
      $$StandardsTableCreateCompanionBuilder,
      $$StandardsTableUpdateCompanionBuilder,
      (
        StandardZeile,
        BaseReferences<_$ErryDatenbank, $StandardsTable, StandardZeile>,
      ),
      StandardZeile,
      PrefetchHooks Function()
    >;
typedef $$StileTableCreateCompanionBuilder = StileCompanion Function({
  required String id,
  required String name,
  Value<String?> projektId,
  Value<Map<String, Object?>> stil,
  Value<DateTime?> geloeschtAm,
  Value<int> rowid,
});
typedef $$StileTableUpdateCompanionBuilder = StileCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> projektId,
  Value<Map<String, Object?>> stil,
  Value<DateTime?> geloeschtAm,
  Value<int> rowid,
});

class $$StileTableFilterComposer
    extends Composer<_$ErryDatenbank, $StileTable> {
  $$StileTableFilterComposer({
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

  ColumnFilters<String> get projektId => $composableBuilder(
    column: $table.projektId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Map<String, Object?>,
    Map<String, Object>,
    String
  >
  get stil => $composableBuilder(
    column: $table.stil,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StileTableOrderingComposer
    extends Composer<_$ErryDatenbank, $StileTable> {
  $$StileTableOrderingComposer({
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

  ColumnOrderings<String> get projektId => $composableBuilder(
    column: $table.projektId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stil => $composableBuilder(
    column: $table.stil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StileTableAnnotationComposer
    extends Composer<_$ErryDatenbank, $StileTable> {
  $$StileTableAnnotationComposer({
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

  GeneratedColumn<String> get projektId =>
      $composableBuilder(column: $table.projektId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, Object?>, String> get stil =>
      $composableBuilder(column: $table.stil, builder: (column) => column);

  GeneratedColumn<DateTime> get geloeschtAm => $composableBuilder(
    column: $table.geloeschtAm,
    builder: (column) => column,
  );
}

class $$StileTableTableManager
    extends
        RootTableManager<
          _$ErryDatenbank,
          $StileTable,
          StilZeile,
          $$StileTableFilterComposer,
          $$StileTableOrderingComposer,
          $$StileTableAnnotationComposer,
          $$StileTableCreateCompanionBuilder,
          $$StileTableUpdateCompanionBuilder,
          (StilZeile, BaseReferences<_$ErryDatenbank, $StileTable, StilZeile>),
          StilZeile,
          PrefetchHooks Function()
        > {
  $$StileTableTableManager(_$ErryDatenbank db, $StileTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StileTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StileTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StileTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> projektId = const Value.absent(),
                Value<Map<String, Object?>> stil = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StileCompanion(
                id: id,
                name: name,
                projektId: projektId,
                stil: stil,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> projektId = const Value.absent(),
                Value<Map<String, Object?>> stil = const Value.absent(),
                Value<DateTime?> geloeschtAm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StileCompanion.insert(
                id: id,
                name: name,
                projektId: projektId,
                stil: stil,
                geloeschtAm: geloeschtAm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StileTable, StilZeile>(table),
                  BaseReferences<_$ErryDatenbank, $StileTable, StilZeile>(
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

typedef $$StileTableProcessedTableManager =
    ProcessedTableManager<
      _$ErryDatenbank,
      $StileTable,
      StilZeile,
      $$StileTableFilterComposer,
      $$StileTableOrderingComposer,
      $$StileTableAnnotationComposer,
      $$StileTableCreateCompanionBuilder,
      $$StileTableUpdateCompanionBuilder,
      (StilZeile, BaseReferences<_$ErryDatenbank, $StileTable, StilZeile>),
      StilZeile,
      PrefetchHooks Function()
    >;
typedef $$FelderTableCreateCompanionBuilder = FelderCompanion Function({
  required String tabelle,
  required String eintrag,
  required String feld,
  required String wert,
  required String hlc,
  Value<int> rowid,
});
typedef $$FelderTableUpdateCompanionBuilder = FelderCompanion Function({
  Value<String> tabelle,
  Value<String> eintrag,
  Value<String> feld,
  Value<String> wert,
  Value<String> hlc,
  Value<int> rowid,
});

class $$FelderTableFilterComposer
    extends Composer<_$ErryDatenbank, $FelderTable> {
  $$FelderTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tabelle => $composableBuilder(
    column: $table.tabelle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eintrag => $composableBuilder(
    column: $table.eintrag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feld => $composableBuilder(
    column: $table.feld,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wert => $composableBuilder(
    column: $table.wert,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FelderTableOrderingComposer
    extends Composer<_$ErryDatenbank, $FelderTable> {
  $$FelderTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tabelle => $composableBuilder(
    column: $table.tabelle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eintrag => $composableBuilder(
    column: $table.eintrag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feld => $composableBuilder(
    column: $table.feld,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wert => $composableBuilder(
    column: $table.wert,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FelderTableAnnotationComposer
    extends Composer<_$ErryDatenbank, $FelderTable> {
  $$FelderTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tabelle =>
      $composableBuilder(column: $table.tabelle, builder: (column) => column);

  GeneratedColumn<String> get eintrag =>
      $composableBuilder(column: $table.eintrag, builder: (column) => column);

  GeneratedColumn<String> get feld =>
      $composableBuilder(column: $table.feld, builder: (column) => column);

  GeneratedColumn<String> get wert =>
      $composableBuilder(column: $table.wert, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);
}

class $$FelderTableTableManager
    extends
        RootTableManager<
          _$ErryDatenbank,
          $FelderTable,
          FeldZeile,
          $$FelderTableFilterComposer,
          $$FelderTableOrderingComposer,
          $$FelderTableAnnotationComposer,
          $$FelderTableCreateCompanionBuilder,
          $$FelderTableUpdateCompanionBuilder,
          (FeldZeile, BaseReferences<_$ErryDatenbank, $FelderTable, FeldZeile>),
          FeldZeile,
          PrefetchHooks Function()
        > {
  $$FelderTableTableManager(_$ErryDatenbank db, $FelderTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FelderTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FelderTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FelderTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tabelle = const Value.absent(),
                Value<String> eintrag = const Value.absent(),
                Value<String> feld = const Value.absent(),
                Value<String> wert = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FelderCompanion(
                tabelle: tabelle,
                eintrag: eintrag,
                feld: feld,
                wert: wert,
                hlc: hlc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tabelle,
                required String eintrag,
                required String feld,
                required String wert,
                required String hlc,
                Value<int> rowid = const Value.absent(),
              }) => FelderCompanion.insert(
                tabelle: tabelle,
                eintrag: eintrag,
                feld: feld,
                wert: wert,
                hlc: hlc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FelderTable, FeldZeile>(table),
                  BaseReferences<_$ErryDatenbank, $FelderTable, FeldZeile>(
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

typedef $$FelderTableProcessedTableManager =
    ProcessedTableManager<
      _$ErryDatenbank,
      $FelderTable,
      FeldZeile,
      $$FelderTableFilterComposer,
      $$FelderTableOrderingComposer,
      $$FelderTableAnnotationComposer,
      $$FelderTableCreateCompanionBuilder,
      $$FelderTableUpdateCompanionBuilder,
      (FeldZeile, BaseReferences<_$ErryDatenbank, $FelderTable, FeldZeile>),
      FeldZeile,
      PrefetchHooks Function()
    >;
typedef $$AusgangTableCreateCompanionBuilder = AusgangCompanion Function({
  Value<int> nr,
  required String aenderung,
});
typedef $$AusgangTableUpdateCompanionBuilder = AusgangCompanion Function({
  Value<int> nr,
  Value<String> aenderung,
});

class $$AusgangTableFilterComposer
    extends Composer<_$ErryDatenbank, $AusgangTable> {
  $$AusgangTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get nr => $composableBuilder(
    column: $table.nr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aenderung => $composableBuilder(
    column: $table.aenderung,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AusgangTableOrderingComposer
    extends Composer<_$ErryDatenbank, $AusgangTable> {
  $$AusgangTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get nr => $composableBuilder(
    column: $table.nr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aenderung => $composableBuilder(
    column: $table.aenderung,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AusgangTableAnnotationComposer
    extends Composer<_$ErryDatenbank, $AusgangTable> {
  $$AusgangTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get nr =>
      $composableBuilder(column: $table.nr, builder: (column) => column);

  GeneratedColumn<String> get aenderung =>
      $composableBuilder(column: $table.aenderung, builder: (column) => column);
}

class $$AusgangTableTableManager
    extends
        RootTableManager<
          _$ErryDatenbank,
          $AusgangTable,
          AusgangZeile,
          $$AusgangTableFilterComposer,
          $$AusgangTableOrderingComposer,
          $$AusgangTableAnnotationComposer,
          $$AusgangTableCreateCompanionBuilder,
          $$AusgangTableUpdateCompanionBuilder,
          (
            AusgangZeile,
            BaseReferences<_$ErryDatenbank, $AusgangTable, AusgangZeile>,
          ),
          AusgangZeile,
          PrefetchHooks Function()
        > {
  $$AusgangTableTableManager(_$ErryDatenbank db, $AusgangTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AusgangTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AusgangTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AusgangTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> nr = const Value.absent(),
            Value<String> aenderung = const Value.absent(),
          }) => AusgangCompanion(nr: nr, aenderung: aenderung),
          createCompanionCallback: ({
            Value<int> nr = const Value.absent(),
            required String aenderung,
          }) => AusgangCompanion.insert(nr: nr, aenderung: aenderung),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AusgangTable, AusgangZeile>(table),
                  BaseReferences<_$ErryDatenbank, $AusgangTable, AusgangZeile>(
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

typedef $$AusgangTableProcessedTableManager =
    ProcessedTableManager<
      _$ErryDatenbank,
      $AusgangTable,
      AusgangZeile,
      $$AusgangTableFilterComposer,
      $$AusgangTableOrderingComposer,
      $$AusgangTableAnnotationComposer,
      $$AusgangTableCreateCompanionBuilder,
      $$AusgangTableUpdateCompanionBuilder,
      (
        AusgangZeile,
        BaseReferences<_$ErryDatenbank, $AusgangTable, AusgangZeile>,
      ),
      AusgangZeile,
      PrefetchHooks Function()
    >;
typedef $$SyncWerteTableCreateCompanionBuilder = SyncWerteCompanion Function({
  required String schluessel,
  required String wert,
  Value<int> rowid,
});
typedef $$SyncWerteTableUpdateCompanionBuilder = SyncWerteCompanion Function({
  Value<String> schluessel,
  Value<String> wert,
  Value<int> rowid,
});

class $$SyncWerteTableFilterComposer
    extends Composer<_$ErryDatenbank, $SyncWerteTable> {
  $$SyncWerteTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get schluessel => $composableBuilder(
    column: $table.schluessel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wert => $composableBuilder(
    column: $table.wert,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncWerteTableOrderingComposer
    extends Composer<_$ErryDatenbank, $SyncWerteTable> {
  $$SyncWerteTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get schluessel => $composableBuilder(
    column: $table.schluessel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wert => $composableBuilder(
    column: $table.wert,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncWerteTableAnnotationComposer
    extends Composer<_$ErryDatenbank, $SyncWerteTable> {
  $$SyncWerteTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get schluessel => $composableBuilder(
    column: $table.schluessel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wert =>
      $composableBuilder(column: $table.wert, builder: (column) => column);
}

class $$SyncWerteTableTableManager
    extends
        RootTableManager<
          _$ErryDatenbank,
          $SyncWerteTable,
          SyncWertZeile,
          $$SyncWerteTableFilterComposer,
          $$SyncWerteTableOrderingComposer,
          $$SyncWerteTableAnnotationComposer,
          $$SyncWerteTableCreateCompanionBuilder,
          $$SyncWerteTableUpdateCompanionBuilder,
          (
            SyncWertZeile,
            BaseReferences<_$ErryDatenbank, $SyncWerteTable, SyncWertZeile>,
          ),
          SyncWertZeile,
          PrefetchHooks Function()
        > {
  $$SyncWerteTableTableManager(_$ErryDatenbank db, $SyncWerteTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncWerteTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncWerteTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncWerteTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> schluessel = const Value.absent(),
                Value<String> wert = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncWerteCompanion(
                schluessel: schluessel,
                wert: wert,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String schluessel,
                required String wert,
                Value<int> rowid = const Value.absent(),
              }) => SyncWerteCompanion.insert(
                schluessel: schluessel,
                wert: wert,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncWerteTable, SyncWertZeile>(table),
                  BaseReferences<
                    _$ErryDatenbank,
                    $SyncWerteTable,
                    SyncWertZeile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncWerteTableProcessedTableManager =
    ProcessedTableManager<
      _$ErryDatenbank,
      $SyncWerteTable,
      SyncWertZeile,
      $$SyncWerteTableFilterComposer,
      $$SyncWerteTableOrderingComposer,
      $$SyncWerteTableAnnotationComposer,
      $$SyncWerteTableCreateCompanionBuilder,
      $$SyncWerteTableUpdateCompanionBuilder,
      (
        SyncWertZeile,
        BaseReferences<_$ErryDatenbank, $SyncWerteTable, SyncWertZeile>,
      ),
      SyncWertZeile,
      PrefetchHooks Function()
    >;
typedef $$FassungenTableCreateCompanionBuilder = FassungenCompanion Function({
  required String tabelle,
  required String eintrag,
  required String hlc,
  required String basis,
  required String wert,
  Value<int> rowid,
});
typedef $$FassungenTableUpdateCompanionBuilder = FassungenCompanion Function({
  Value<String> tabelle,
  Value<String> eintrag,
  Value<String> hlc,
  Value<String> basis,
  Value<String> wert,
  Value<int> rowid,
});

class $$FassungenTableFilterComposer
    extends Composer<_$ErryDatenbank, $FassungenTable> {
  $$FassungenTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tabelle => $composableBuilder(
    column: $table.tabelle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eintrag => $composableBuilder(
    column: $table.eintrag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get basis => $composableBuilder(
    column: $table.basis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wert => $composableBuilder(
    column: $table.wert,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FassungenTableOrderingComposer
    extends Composer<_$ErryDatenbank, $FassungenTable> {
  $$FassungenTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tabelle => $composableBuilder(
    column: $table.tabelle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eintrag => $composableBuilder(
    column: $table.eintrag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get basis => $composableBuilder(
    column: $table.basis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wert => $composableBuilder(
    column: $table.wert,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FassungenTableAnnotationComposer
    extends Composer<_$ErryDatenbank, $FassungenTable> {
  $$FassungenTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tabelle =>
      $composableBuilder(column: $table.tabelle, builder: (column) => column);

  GeneratedColumn<String> get eintrag =>
      $composableBuilder(column: $table.eintrag, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get basis =>
      $composableBuilder(column: $table.basis, builder: (column) => column);

  GeneratedColumn<String> get wert =>
      $composableBuilder(column: $table.wert, builder: (column) => column);
}

class $$FassungenTableTableManager
    extends
        RootTableManager<
          _$ErryDatenbank,
          $FassungenTable,
          FassungZeile,
          $$FassungenTableFilterComposer,
          $$FassungenTableOrderingComposer,
          $$FassungenTableAnnotationComposer,
          $$FassungenTableCreateCompanionBuilder,
          $$FassungenTableUpdateCompanionBuilder,
          (
            FassungZeile,
            BaseReferences<_$ErryDatenbank, $FassungenTable, FassungZeile>,
          ),
          FassungZeile,
          PrefetchHooks Function()
        > {
  $$FassungenTableTableManager(_$ErryDatenbank db, $FassungenTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FassungenTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FassungenTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FassungenTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tabelle = const Value.absent(),
                Value<String> eintrag = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> basis = const Value.absent(),
                Value<String> wert = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FassungenCompanion(
                tabelle: tabelle,
                eintrag: eintrag,
                hlc: hlc,
                basis: basis,
                wert: wert,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tabelle,
                required String eintrag,
                required String hlc,
                required String basis,
                required String wert,
                Value<int> rowid = const Value.absent(),
              }) => FassungenCompanion.insert(
                tabelle: tabelle,
                eintrag: eintrag,
                hlc: hlc,
                basis: basis,
                wert: wert,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FassungenTable, FassungZeile>(table),
                  BaseReferences<
                    _$ErryDatenbank,
                    $FassungenTable,
                    FassungZeile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FassungenTableProcessedTableManager =
    ProcessedTableManager<
      _$ErryDatenbank,
      $FassungenTable,
      FassungZeile,
      $$FassungenTableFilterComposer,
      $$FassungenTableOrderingComposer,
      $$FassungenTableAnnotationComposer,
      $$FassungenTableCreateCompanionBuilder,
      $$FassungenTableUpdateCompanionBuilder,
      (
        FassungZeile,
        BaseReferences<_$ErryDatenbank, $FassungenTable, FassungZeile>,
      ),
      FassungZeile,
      PrefetchHooks Function()
    >;

class $ErryDatenbankManager {
  final _$ErryDatenbank _db;
  $ErryDatenbankManager(this._db);
  $SuchindexTableManager get suchindex =>
      $SuchindexTableManager(_db, _db.suchindex);
  $$ProjekteTableTableManager get projekte =>
      $$ProjekteTableTableManager(_db, _db.projekte);
  $$SeitenTableTableManager get seiten =>
      $$SeitenTableTableManager(_db, _db.seiten);
  $$SeitenTexteTableTableManager get seitenTexte =>
      $$SeitenTexteTableTableManager(_db, _db.seitenTexte);
  $$ElementeTableTableManager get elemente =>
      $$ElementeTableTableManager(_db, _db.elemente);
  $$AufgabenTableTableManager get aufgaben =>
      $$AufgabenTableTableManager(_db, _db.aufgaben);
  $$EingaengeTableTableManager get eingaenge =>
      $$EingaengeTableTableManager(_db, _db.eingaenge);
  $$BereicheTableTableManager get bereiche =>
      $$BereicheTableTableManager(_db, _db.bereiche);
  $$KalenderRegelnTableTableManager get kalenderRegeln =>
      $$KalenderRegelnTableTableManager(_db, _db.kalenderRegeln);
  $$TermineTableTableManager get termine =>
      $$TermineTableTableManager(_db, _db.termine);
  $$StandardsTableTableManager get standards =>
      $$StandardsTableTableManager(_db, _db.standards);
  $$StileTableTableManager get stile =>
      $$StileTableTableManager(_db, _db.stile);
  $$FelderTableTableManager get felder =>
      $$FelderTableTableManager(_db, _db.felder);
  $$AusgangTableTableManager get ausgang =>
      $$AusgangTableTableManager(_db, _db.ausgang);
  $$SyncWerteTableTableManager get syncWerte =>
      $$SyncWerteTableTableManager(_db, _db.syncWerte);
  $$FassungenTableTableManager get fassungen =>
      $$FassungenTableTableManager(_db, _db.fassungen);
}

class SuchtrefferResult {
  final String art;
  final String eintrag;
  final String projekt;
  final String titel;
  final String? ausschnitt;
  SuchtrefferResult({
    required this.art,
    required this.eintrag,
    required this.projekt,
    required this.titel,
    this.ausschnitt,
  });
}
