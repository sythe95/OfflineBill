// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $BusinessProfileTableTable extends BusinessProfileTable
    with TableInfo<$BusinessProfileTableTable, BusinessProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BusinessProfileTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessNameMeta =
      const VerificationMeta('businessName');
  @override
  late final GeneratedColumn<String> businessName = GeneratedColumn<String>(
      'business_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _addressLine1Meta =
      const VerificationMeta('addressLine1');
  @override
  late final GeneratedColumn<String> addressLine1 = GeneratedColumn<String>(
      'address_line1', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _addressLine2Meta =
      const VerificationMeta('addressLine2');
  @override
  late final GeneratedColumn<String> addressLine2 = GeneratedColumn<String>(
      'address_line2', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
      'city', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _stateRegionMeta =
      const VerificationMeta('stateRegion');
  @override
  late final GeneratedColumn<String> stateRegion = GeneratedColumn<String>(
      'state_region', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _postalCodeMeta =
      const VerificationMeta('postalCode');
  @override
  late final GeneratedColumn<String> postalCode = GeneratedColumn<String>(
      'postal_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _countryCodeMeta =
      const VerificationMeta('countryCode');
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
      'country_code', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('IN'));
  static const VerificationMeta _currencyCodeMeta =
      const VerificationMeta('currencyCode');
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
      'currency_code', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('INR'));
  static const VerificationMeta _invoicePrefixMeta =
      const VerificationMeta('invoicePrefix');
  @override
  late final GeneratedColumn<String> invoicePrefix = GeneratedColumn<String>(
      'invoice_prefix', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('INV'));
  static const VerificationMeta _defaultTermsMeta =
      const VerificationMeta('defaultTerms');
  @override
  late final GeneratedColumn<String> defaultTerms = GeneratedColumn<String>(
      'default_terms', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _logoRelativePathMeta =
      const VerificationMeta('logoRelativePath');
  @override
  late final GeneratedColumn<String> logoRelativePath = GeneratedColumn<String>(
      'logo_relative_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _gstinMeta = const VerificationMeta('gstin');
  @override
  late final GeneratedColumn<String> gstin = GeneratedColumn<String>(
      'gstin', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _signatureImageMeta =
      const VerificationMeta('signatureImage');
  @override
  late final GeneratedColumn<String> signatureImage = GeneratedColumn<String>(
      'signature_image', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessName,
        phone,
        email,
        addressLine1,
        addressLine2,
        city,
        stateRegion,
        postalCode,
        countryCode,
        currencyCode,
        invoicePrefix,
        defaultTerms,
        logoRelativePath,
        gstin,
        signatureImage,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'business_profile';
  @override
  VerificationContext validateIntegrity(Insertable<BusinessProfileRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_name')) {
      context.handle(
          _businessNameMeta,
          businessName.isAcceptableOrUnknown(
              data['business_name']!, _businessNameMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('address_line1')) {
      context.handle(
          _addressLine1Meta,
          addressLine1.isAcceptableOrUnknown(
              data['address_line1']!, _addressLine1Meta));
    }
    if (data.containsKey('address_line2')) {
      context.handle(
          _addressLine2Meta,
          addressLine2.isAcceptableOrUnknown(
              data['address_line2']!, _addressLine2Meta));
    }
    if (data.containsKey('city')) {
      context.handle(
          _cityMeta, city.isAcceptableOrUnknown(data['city']!, _cityMeta));
    }
    if (data.containsKey('state_region')) {
      context.handle(
          _stateRegionMeta,
          stateRegion.isAcceptableOrUnknown(
              data['state_region']!, _stateRegionMeta));
    }
    if (data.containsKey('postal_code')) {
      context.handle(
          _postalCodeMeta,
          postalCode.isAcceptableOrUnknown(
              data['postal_code']!, _postalCodeMeta));
    }
    if (data.containsKey('country_code')) {
      context.handle(
          _countryCodeMeta,
          countryCode.isAcceptableOrUnknown(
              data['country_code']!, _countryCodeMeta));
    }
    if (data.containsKey('currency_code')) {
      context.handle(
          _currencyCodeMeta,
          currencyCode.isAcceptableOrUnknown(
              data['currency_code']!, _currencyCodeMeta));
    }
    if (data.containsKey('invoice_prefix')) {
      context.handle(
          _invoicePrefixMeta,
          invoicePrefix.isAcceptableOrUnknown(
              data['invoice_prefix']!, _invoicePrefixMeta));
    }
    if (data.containsKey('default_terms')) {
      context.handle(
          _defaultTermsMeta,
          defaultTerms.isAcceptableOrUnknown(
              data['default_terms']!, _defaultTermsMeta));
    }
    if (data.containsKey('logo_relative_path')) {
      context.handle(
          _logoRelativePathMeta,
          logoRelativePath.isAcceptableOrUnknown(
              data['logo_relative_path']!, _logoRelativePathMeta));
    }
    if (data.containsKey('gstin')) {
      context.handle(
          _gstinMeta, gstin.isAcceptableOrUnknown(data['gstin']!, _gstinMeta));
    }
    if (data.containsKey('signature_image')) {
      context.handle(
          _signatureImageMeta,
          signatureImage.isAcceptableOrUnknown(
              data['signature_image']!, _signatureImageMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BusinessProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BusinessProfileRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_name'])!,
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email']),
      addressLine1: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address_line1']),
      addressLine2: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address_line2']),
      city: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}city']),
      stateRegion: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state_region']),
      postalCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}postal_code']),
      countryCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}country_code'])!,
      currencyCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency_code'])!,
      invoicePrefix: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invoice_prefix'])!,
      defaultTerms: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}default_terms']),
      logoRelativePath: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}logo_relative_path']),
      gstin: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}gstin']),
      signatureImage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}signature_image']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $BusinessProfileTableTable createAlias(String alias) {
    return $BusinessProfileTableTable(attachedDatabase, alias);
  }
}

class BusinessProfileRow extends DataClass
    implements Insertable<BusinessProfileRow> {
  final String id;
  final String businessName;
  final String? phone;
  final String? email;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? stateRegion;
  final String? postalCode;
  final String countryCode;
  final String currencyCode;
  final String invoicePrefix;
  final String? defaultTerms;
  final String? logoRelativePath;
  final String? gstin;
  final String? signatureImage;
  final int createdAt;
  final int updatedAt;
  const BusinessProfileRow(
      {required this.id,
      required this.businessName,
      this.phone,
      this.email,
      this.addressLine1,
      this.addressLine2,
      this.city,
      this.stateRegion,
      this.postalCode,
      required this.countryCode,
      required this.currencyCode,
      required this.invoicePrefix,
      this.defaultTerms,
      this.logoRelativePath,
      this.gstin,
      this.signatureImage,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_name'] = Variable<String>(businessName);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || addressLine1 != null) {
      map['address_line1'] = Variable<String>(addressLine1);
    }
    if (!nullToAbsent || addressLine2 != null) {
      map['address_line2'] = Variable<String>(addressLine2);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || stateRegion != null) {
      map['state_region'] = Variable<String>(stateRegion);
    }
    if (!nullToAbsent || postalCode != null) {
      map['postal_code'] = Variable<String>(postalCode);
    }
    map['country_code'] = Variable<String>(countryCode);
    map['currency_code'] = Variable<String>(currencyCode);
    map['invoice_prefix'] = Variable<String>(invoicePrefix);
    if (!nullToAbsent || defaultTerms != null) {
      map['default_terms'] = Variable<String>(defaultTerms);
    }
    if (!nullToAbsent || logoRelativePath != null) {
      map['logo_relative_path'] = Variable<String>(logoRelativePath);
    }
    if (!nullToAbsent || gstin != null) {
      map['gstin'] = Variable<String>(gstin);
    }
    if (!nullToAbsent || signatureImage != null) {
      map['signature_image'] = Variable<String>(signatureImage);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  BusinessProfileTableCompanion toCompanion(bool nullToAbsent) {
    return BusinessProfileTableCompanion(
      id: Value(id),
      businessName: Value(businessName),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      email:
          email == null && nullToAbsent ? const Value.absent() : Value(email),
      addressLine1: addressLine1 == null && nullToAbsent
          ? const Value.absent()
          : Value(addressLine1),
      addressLine2: addressLine2 == null && nullToAbsent
          ? const Value.absent()
          : Value(addressLine2),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      stateRegion: stateRegion == null && nullToAbsent
          ? const Value.absent()
          : Value(stateRegion),
      postalCode: postalCode == null && nullToAbsent
          ? const Value.absent()
          : Value(postalCode),
      countryCode: Value(countryCode),
      currencyCode: Value(currencyCode),
      invoicePrefix: Value(invoicePrefix),
      defaultTerms: defaultTerms == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultTerms),
      logoRelativePath: logoRelativePath == null && nullToAbsent
          ? const Value.absent()
          : Value(logoRelativePath),
      gstin:
          gstin == null && nullToAbsent ? const Value.absent() : Value(gstin),
      signatureImage: signatureImage == null && nullToAbsent
          ? const Value.absent()
          : Value(signatureImage),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BusinessProfileRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BusinessProfileRow(
      id: serializer.fromJson<String>(json['id']),
      businessName: serializer.fromJson<String>(json['businessName']),
      phone: serializer.fromJson<String?>(json['phone']),
      email: serializer.fromJson<String?>(json['email']),
      addressLine1: serializer.fromJson<String?>(json['addressLine1']),
      addressLine2: serializer.fromJson<String?>(json['addressLine2']),
      city: serializer.fromJson<String?>(json['city']),
      stateRegion: serializer.fromJson<String?>(json['stateRegion']),
      postalCode: serializer.fromJson<String?>(json['postalCode']),
      countryCode: serializer.fromJson<String>(json['countryCode']),
      currencyCode: serializer.fromJson<String>(json['currencyCode']),
      invoicePrefix: serializer.fromJson<String>(json['invoicePrefix']),
      defaultTerms: serializer.fromJson<String?>(json['defaultTerms']),
      logoRelativePath: serializer.fromJson<String?>(json['logoRelativePath']),
      gstin: serializer.fromJson<String?>(json['gstin']),
      signatureImage: serializer.fromJson<String?>(json['signatureImage']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessName': serializer.toJson<String>(businessName),
      'phone': serializer.toJson<String?>(phone),
      'email': serializer.toJson<String?>(email),
      'addressLine1': serializer.toJson<String?>(addressLine1),
      'addressLine2': serializer.toJson<String?>(addressLine2),
      'city': serializer.toJson<String?>(city),
      'stateRegion': serializer.toJson<String?>(stateRegion),
      'postalCode': serializer.toJson<String?>(postalCode),
      'countryCode': serializer.toJson<String>(countryCode),
      'currencyCode': serializer.toJson<String>(currencyCode),
      'invoicePrefix': serializer.toJson<String>(invoicePrefix),
      'defaultTerms': serializer.toJson<String?>(defaultTerms),
      'logoRelativePath': serializer.toJson<String?>(logoRelativePath),
      'gstin': serializer.toJson<String?>(gstin),
      'signatureImage': serializer.toJson<String?>(signatureImage),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  BusinessProfileRow copyWith(
          {String? id,
          String? businessName,
          Value<String?> phone = const Value.absent(),
          Value<String?> email = const Value.absent(),
          Value<String?> addressLine1 = const Value.absent(),
          Value<String?> addressLine2 = const Value.absent(),
          Value<String?> city = const Value.absent(),
          Value<String?> stateRegion = const Value.absent(),
          Value<String?> postalCode = const Value.absent(),
          String? countryCode,
          String? currencyCode,
          String? invoicePrefix,
          Value<String?> defaultTerms = const Value.absent(),
          Value<String?> logoRelativePath = const Value.absent(),
          Value<String?> gstin = const Value.absent(),
          Value<String?> signatureImage = const Value.absent(),
          int? createdAt,
          int? updatedAt}) =>
      BusinessProfileRow(
        id: id ?? this.id,
        businessName: businessName ?? this.businessName,
        phone: phone.present ? phone.value : this.phone,
        email: email.present ? email.value : this.email,
        addressLine1:
            addressLine1.present ? addressLine1.value : this.addressLine1,
        addressLine2:
            addressLine2.present ? addressLine2.value : this.addressLine2,
        city: city.present ? city.value : this.city,
        stateRegion: stateRegion.present ? stateRegion.value : this.stateRegion,
        postalCode: postalCode.present ? postalCode.value : this.postalCode,
        countryCode: countryCode ?? this.countryCode,
        currencyCode: currencyCode ?? this.currencyCode,
        invoicePrefix: invoicePrefix ?? this.invoicePrefix,
        defaultTerms:
            defaultTerms.present ? defaultTerms.value : this.defaultTerms,
        logoRelativePath: logoRelativePath.present
            ? logoRelativePath.value
            : this.logoRelativePath,
        gstin: gstin.present ? gstin.value : this.gstin,
        signatureImage:
            signatureImage.present ? signatureImage.value : this.signatureImage,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  BusinessProfileRow copyWithCompanion(BusinessProfileTableCompanion data) {
    return BusinessProfileRow(
      id: data.id.present ? data.id.value : this.id,
      businessName: data.businessName.present
          ? data.businessName.value
          : this.businessName,
      phone: data.phone.present ? data.phone.value : this.phone,
      email: data.email.present ? data.email.value : this.email,
      addressLine1: data.addressLine1.present
          ? data.addressLine1.value
          : this.addressLine1,
      addressLine2: data.addressLine2.present
          ? data.addressLine2.value
          : this.addressLine2,
      city: data.city.present ? data.city.value : this.city,
      stateRegion:
          data.stateRegion.present ? data.stateRegion.value : this.stateRegion,
      postalCode:
          data.postalCode.present ? data.postalCode.value : this.postalCode,
      countryCode:
          data.countryCode.present ? data.countryCode.value : this.countryCode,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      invoicePrefix: data.invoicePrefix.present
          ? data.invoicePrefix.value
          : this.invoicePrefix,
      defaultTerms: data.defaultTerms.present
          ? data.defaultTerms.value
          : this.defaultTerms,
      logoRelativePath: data.logoRelativePath.present
          ? data.logoRelativePath.value
          : this.logoRelativePath,
      gstin: data.gstin.present ? data.gstin.value : this.gstin,
      signatureImage: data.signatureImage.present
          ? data.signatureImage.value
          : this.signatureImage,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BusinessProfileRow(')
          ..write('id: $id, ')
          ..write('businessName: $businessName, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('addressLine1: $addressLine1, ')
          ..write('addressLine2: $addressLine2, ')
          ..write('city: $city, ')
          ..write('stateRegion: $stateRegion, ')
          ..write('postalCode: $postalCode, ')
          ..write('countryCode: $countryCode, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('invoicePrefix: $invoicePrefix, ')
          ..write('defaultTerms: $defaultTerms, ')
          ..write('logoRelativePath: $logoRelativePath, ')
          ..write('gstin: $gstin, ')
          ..write('signatureImage: $signatureImage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      businessName,
      phone,
      email,
      addressLine1,
      addressLine2,
      city,
      stateRegion,
      postalCode,
      countryCode,
      currencyCode,
      invoicePrefix,
      defaultTerms,
      logoRelativePath,
      gstin,
      signatureImage,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BusinessProfileRow &&
          other.id == this.id &&
          other.businessName == this.businessName &&
          other.phone == this.phone &&
          other.email == this.email &&
          other.addressLine1 == this.addressLine1 &&
          other.addressLine2 == this.addressLine2 &&
          other.city == this.city &&
          other.stateRegion == this.stateRegion &&
          other.postalCode == this.postalCode &&
          other.countryCode == this.countryCode &&
          other.currencyCode == this.currencyCode &&
          other.invoicePrefix == this.invoicePrefix &&
          other.defaultTerms == this.defaultTerms &&
          other.logoRelativePath == this.logoRelativePath &&
          other.gstin == this.gstin &&
          other.signatureImage == this.signatureImage &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BusinessProfileTableCompanion
    extends UpdateCompanion<BusinessProfileRow> {
  final Value<String> id;
  final Value<String> businessName;
  final Value<String?> phone;
  final Value<String?> email;
  final Value<String?> addressLine1;
  final Value<String?> addressLine2;
  final Value<String?> city;
  final Value<String?> stateRegion;
  final Value<String?> postalCode;
  final Value<String> countryCode;
  final Value<String> currencyCode;
  final Value<String> invoicePrefix;
  final Value<String?> defaultTerms;
  final Value<String?> logoRelativePath;
  final Value<String?> gstin;
  final Value<String?> signatureImage;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const BusinessProfileTableCompanion({
    this.id = const Value.absent(),
    this.businessName = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.addressLine1 = const Value.absent(),
    this.addressLine2 = const Value.absent(),
    this.city = const Value.absent(),
    this.stateRegion = const Value.absent(),
    this.postalCode = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.invoicePrefix = const Value.absent(),
    this.defaultTerms = const Value.absent(),
    this.logoRelativePath = const Value.absent(),
    this.gstin = const Value.absent(),
    this.signatureImage = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BusinessProfileTableCompanion.insert({
    required String id,
    this.businessName = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.addressLine1 = const Value.absent(),
    this.addressLine2 = const Value.absent(),
    this.city = const Value.absent(),
    this.stateRegion = const Value.absent(),
    this.postalCode = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.invoicePrefix = const Value.absent(),
    this.defaultTerms = const Value.absent(),
    this.logoRelativePath = const Value.absent(),
    this.gstin = const Value.absent(),
    this.signatureImage = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<BusinessProfileRow> custom({
    Expression<String>? id,
    Expression<String>? businessName,
    Expression<String>? phone,
    Expression<String>? email,
    Expression<String>? addressLine1,
    Expression<String>? addressLine2,
    Expression<String>? city,
    Expression<String>? stateRegion,
    Expression<String>? postalCode,
    Expression<String>? countryCode,
    Expression<String>? currencyCode,
    Expression<String>? invoicePrefix,
    Expression<String>? defaultTerms,
    Expression<String>? logoRelativePath,
    Expression<String>? gstin,
    Expression<String>? signatureImage,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessName != null) 'business_name': businessName,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (addressLine1 != null) 'address_line1': addressLine1,
      if (addressLine2 != null) 'address_line2': addressLine2,
      if (city != null) 'city': city,
      if (stateRegion != null) 'state_region': stateRegion,
      if (postalCode != null) 'postal_code': postalCode,
      if (countryCode != null) 'country_code': countryCode,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (invoicePrefix != null) 'invoice_prefix': invoicePrefix,
      if (defaultTerms != null) 'default_terms': defaultTerms,
      if (logoRelativePath != null) 'logo_relative_path': logoRelativePath,
      if (gstin != null) 'gstin': gstin,
      if (signatureImage != null) 'signature_image': signatureImage,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BusinessProfileTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessName,
      Value<String?>? phone,
      Value<String?>? email,
      Value<String?>? addressLine1,
      Value<String?>? addressLine2,
      Value<String?>? city,
      Value<String?>? stateRegion,
      Value<String?>? postalCode,
      Value<String>? countryCode,
      Value<String>? currencyCode,
      Value<String>? invoicePrefix,
      Value<String?>? defaultTerms,
      Value<String?>? logoRelativePath,
      Value<String?>? gstin,
      Value<String?>? signatureImage,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int>? rowid}) {
    return BusinessProfileTableCompanion(
      id: id ?? this.id,
      businessName: businessName ?? this.businessName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      stateRegion: stateRegion ?? this.stateRegion,
      postalCode: postalCode ?? this.postalCode,
      countryCode: countryCode ?? this.countryCode,
      currencyCode: currencyCode ?? this.currencyCode,
      invoicePrefix: invoicePrefix ?? this.invoicePrefix,
      defaultTerms: defaultTerms ?? this.defaultTerms,
      logoRelativePath: logoRelativePath ?? this.logoRelativePath,
      gstin: gstin ?? this.gstin,
      signatureImage: signatureImage ?? this.signatureImage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessName.present) {
      map['business_name'] = Variable<String>(businessName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (addressLine1.present) {
      map['address_line1'] = Variable<String>(addressLine1.value);
    }
    if (addressLine2.present) {
      map['address_line2'] = Variable<String>(addressLine2.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (stateRegion.present) {
      map['state_region'] = Variable<String>(stateRegion.value);
    }
    if (postalCode.present) {
      map['postal_code'] = Variable<String>(postalCode.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (invoicePrefix.present) {
      map['invoice_prefix'] = Variable<String>(invoicePrefix.value);
    }
    if (defaultTerms.present) {
      map['default_terms'] = Variable<String>(defaultTerms.value);
    }
    if (logoRelativePath.present) {
      map['logo_relative_path'] = Variable<String>(logoRelativePath.value);
    }
    if (gstin.present) {
      map['gstin'] = Variable<String>(gstin.value);
    }
    if (signatureImage.present) {
      map['signature_image'] = Variable<String>(signatureImage.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BusinessProfileTableCompanion(')
          ..write('id: $id, ')
          ..write('businessName: $businessName, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('addressLine1: $addressLine1, ')
          ..write('addressLine2: $addressLine2, ')
          ..write('city: $city, ')
          ..write('stateRegion: $stateRegion, ')
          ..write('postalCode: $postalCode, ')
          ..write('countryCode: $countryCode, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('invoicePrefix: $invoicePrefix, ')
          ..write('defaultTerms: $defaultTerms, ')
          ..write('logoRelativePath: $logoRelativePath, ')
          ..write('gstin: $gstin, ')
          ..write('signatureImage: $signatureImage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvoiceSequencesTableTable extends InvoiceSequencesTable
    with TableInfo<$InvoiceSequencesTableTable, InvoiceSequenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoiceSequencesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL REFERENCES business_profile(id) ON DELETE RESTRICT');
  static const VerificationMeta _nextValueMeta =
      const VerificationMeta('nextValue');
  @override
  late final GeneratedColumn<int> nextValue = GeneratedColumn<int>(
      'next_value', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [businessId, nextValue, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoice_sequences';
  @override
  VerificationContext validateIntegrity(Insertable<InvoiceSequenceRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('next_value')) {
      context.handle(_nextValueMeta,
          nextValue.isAcceptableOrUnknown(data['next_value']!, _nextValueMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {businessId};
  @override
  InvoiceSequenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvoiceSequenceRow(
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      nextValue: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}next_value'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $InvoiceSequencesTableTable createAlias(String alias) {
    return $InvoiceSequencesTableTable(attachedDatabase, alias);
  }
}

class InvoiceSequenceRow extends DataClass
    implements Insertable<InvoiceSequenceRow> {
  final String businessId;
  final int nextValue;
  final int updatedAt;
  const InvoiceSequenceRow(
      {required this.businessId,
      required this.nextValue,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['business_id'] = Variable<String>(businessId);
    map['next_value'] = Variable<int>(nextValue);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  InvoiceSequencesTableCompanion toCompanion(bool nullToAbsent) {
    return InvoiceSequencesTableCompanion(
      businessId: Value(businessId),
      nextValue: Value(nextValue),
      updatedAt: Value(updatedAt),
    );
  }

  factory InvoiceSequenceRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvoiceSequenceRow(
      businessId: serializer.fromJson<String>(json['businessId']),
      nextValue: serializer.fromJson<int>(json['nextValue']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'businessId': serializer.toJson<String>(businessId),
      'nextValue': serializer.toJson<int>(nextValue),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  InvoiceSequenceRow copyWith(
          {String? businessId, int? nextValue, int? updatedAt}) =>
      InvoiceSequenceRow(
        businessId: businessId ?? this.businessId,
        nextValue: nextValue ?? this.nextValue,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  InvoiceSequenceRow copyWithCompanion(InvoiceSequencesTableCompanion data) {
    return InvoiceSequenceRow(
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      nextValue: data.nextValue.present ? data.nextValue.value : this.nextValue,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceSequenceRow(')
          ..write('businessId: $businessId, ')
          ..write('nextValue: $nextValue, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(businessId, nextValue, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvoiceSequenceRow &&
          other.businessId == this.businessId &&
          other.nextValue == this.nextValue &&
          other.updatedAt == this.updatedAt);
}

class InvoiceSequencesTableCompanion
    extends UpdateCompanion<InvoiceSequenceRow> {
  final Value<String> businessId;
  final Value<int> nextValue;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const InvoiceSequencesTableCompanion({
    this.businessId = const Value.absent(),
    this.nextValue = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvoiceSequencesTableCompanion.insert({
    required String businessId,
    this.nextValue = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  })  : businessId = Value(businessId),
        updatedAt = Value(updatedAt);
  static Insertable<InvoiceSequenceRow> custom({
    Expression<String>? businessId,
    Expression<int>? nextValue,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (businessId != null) 'business_id': businessId,
      if (nextValue != null) 'next_value': nextValue,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvoiceSequencesTableCompanion copyWith(
      {Value<String>? businessId,
      Value<int>? nextValue,
      Value<int>? updatedAt,
      Value<int>? rowid}) {
    return InvoiceSequencesTableCompanion(
      businessId: businessId ?? this.businessId,
      nextValue: nextValue ?? this.nextValue,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (nextValue.present) {
      map['next_value'] = Variable<int>(nextValue.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceSequencesTableCompanion(')
          ..write('businessId: $businessId, ')
          ..write('nextValue: $nextValue, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomersTableTable extends CustomersTable
    with TableInfo<$CustomersTableTable, CustomerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL REFERENCES business_profile(id) ON DELETE RESTRICT');
  static const VerificationMeta _displayNameMeta =
      const VerificationMeta('displayName');
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
      'display_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _addressLine1Meta =
      const VerificationMeta('addressLine1');
  @override
  late final GeneratedColumn<String> addressLine1 = GeneratedColumn<String>(
      'address_line1', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _addressLine2Meta =
      const VerificationMeta('addressLine2');
  @override
  late final GeneratedColumn<String> addressLine2 = GeneratedColumn<String>(
      'address_line2', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
      'city', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _stateRegionMeta =
      const VerificationMeta('stateRegion');
  @override
  late final GeneratedColumn<String> stateRegion = GeneratedColumn<String>(
      'state_region', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _postalCodeMeta =
      const VerificationMeta('postalCode');
  @override
  late final GeneratedColumn<String> postalCode = GeneratedColumn<String>(
      'postal_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _countryCodeMeta =
      const VerificationMeta('countryCode');
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
      'country_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isArchivedMeta =
      const VerificationMeta('isArchived');
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
      'is_archived', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_archived" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        displayName,
        phone,
        email,
        addressLine1,
        addressLine2,
        city,
        stateRegion,
        postalCode,
        countryCode,
        notes,
        isArchived,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(Insertable<CustomerRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
          _displayNameMeta,
          displayName.isAcceptableOrUnknown(
              data['display_name']!, _displayNameMeta));
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('address_line1')) {
      context.handle(
          _addressLine1Meta,
          addressLine1.isAcceptableOrUnknown(
              data['address_line1']!, _addressLine1Meta));
    }
    if (data.containsKey('address_line2')) {
      context.handle(
          _addressLine2Meta,
          addressLine2.isAcceptableOrUnknown(
              data['address_line2']!, _addressLine2Meta));
    }
    if (data.containsKey('city')) {
      context.handle(
          _cityMeta, city.isAcceptableOrUnknown(data['city']!, _cityMeta));
    }
    if (data.containsKey('state_region')) {
      context.handle(
          _stateRegionMeta,
          stateRegion.isAcceptableOrUnknown(
              data['state_region']!, _stateRegionMeta));
    }
    if (data.containsKey('postal_code')) {
      context.handle(
          _postalCodeMeta,
          postalCode.isAcceptableOrUnknown(
              data['postal_code']!, _postalCodeMeta));
    }
    if (data.containsKey('country_code')) {
      context.handle(
          _countryCodeMeta,
          countryCode.isAcceptableOrUnknown(
              data['country_code']!, _countryCodeMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('is_archived')) {
      context.handle(
          _isArchivedMeta,
          isArchived.isAcceptableOrUnknown(
              data['is_archived']!, _isArchivedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      displayName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}display_name'])!,
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email']),
      addressLine1: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address_line1']),
      addressLine2: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address_line2']),
      city: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}city']),
      stateRegion: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state_region']),
      postalCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}postal_code']),
      countryCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}country_code']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      isArchived: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_archived'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $CustomersTableTable createAlias(String alias) {
    return $CustomersTableTable(attachedDatabase, alias);
  }
}

class CustomerRow extends DataClass implements Insertable<CustomerRow> {
  final String id;
  final String businessId;
  final String displayName;
  final String? phone;
  final String? email;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? stateRegion;
  final String? postalCode;
  final String? countryCode;
  final String? notes;
  final bool isArchived;
  final int createdAt;
  final int updatedAt;
  const CustomerRow(
      {required this.id,
      required this.businessId,
      required this.displayName,
      this.phone,
      this.email,
      this.addressLine1,
      this.addressLine2,
      this.city,
      this.stateRegion,
      this.postalCode,
      this.countryCode,
      this.notes,
      required this.isArchived,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || addressLine1 != null) {
      map['address_line1'] = Variable<String>(addressLine1);
    }
    if (!nullToAbsent || addressLine2 != null) {
      map['address_line2'] = Variable<String>(addressLine2);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || stateRegion != null) {
      map['state_region'] = Variable<String>(stateRegion);
    }
    if (!nullToAbsent || postalCode != null) {
      map['postal_code'] = Variable<String>(postalCode);
    }
    if (!nullToAbsent || countryCode != null) {
      map['country_code'] = Variable<String>(countryCode);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_archived'] = Variable<bool>(isArchived);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  CustomersTableCompanion toCompanion(bool nullToAbsent) {
    return CustomersTableCompanion(
      id: Value(id),
      businessId: Value(businessId),
      displayName: Value(displayName),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      email:
          email == null && nullToAbsent ? const Value.absent() : Value(email),
      addressLine1: addressLine1 == null && nullToAbsent
          ? const Value.absent()
          : Value(addressLine1),
      addressLine2: addressLine2 == null && nullToAbsent
          ? const Value.absent()
          : Value(addressLine2),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      stateRegion: stateRegion == null && nullToAbsent
          ? const Value.absent()
          : Value(stateRegion),
      postalCode: postalCode == null && nullToAbsent
          ? const Value.absent()
          : Value(postalCode),
      countryCode: countryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(countryCode),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CustomerRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      phone: serializer.fromJson<String?>(json['phone']),
      email: serializer.fromJson<String?>(json['email']),
      addressLine1: serializer.fromJson<String?>(json['addressLine1']),
      addressLine2: serializer.fromJson<String?>(json['addressLine2']),
      city: serializer.fromJson<String?>(json['city']),
      stateRegion: serializer.fromJson<String?>(json['stateRegion']),
      postalCode: serializer.fromJson<String?>(json['postalCode']),
      countryCode: serializer.fromJson<String?>(json['countryCode']),
      notes: serializer.fromJson<String?>(json['notes']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'displayName': serializer.toJson<String>(displayName),
      'phone': serializer.toJson<String?>(phone),
      'email': serializer.toJson<String?>(email),
      'addressLine1': serializer.toJson<String?>(addressLine1),
      'addressLine2': serializer.toJson<String?>(addressLine2),
      'city': serializer.toJson<String?>(city),
      'stateRegion': serializer.toJson<String?>(stateRegion),
      'postalCode': serializer.toJson<String?>(postalCode),
      'countryCode': serializer.toJson<String?>(countryCode),
      'notes': serializer.toJson<String?>(notes),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  CustomerRow copyWith(
          {String? id,
          String? businessId,
          String? displayName,
          Value<String?> phone = const Value.absent(),
          Value<String?> email = const Value.absent(),
          Value<String?> addressLine1 = const Value.absent(),
          Value<String?> addressLine2 = const Value.absent(),
          Value<String?> city = const Value.absent(),
          Value<String?> stateRegion = const Value.absent(),
          Value<String?> postalCode = const Value.absent(),
          Value<String?> countryCode = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          bool? isArchived,
          int? createdAt,
          int? updatedAt}) =>
      CustomerRow(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        displayName: displayName ?? this.displayName,
        phone: phone.present ? phone.value : this.phone,
        email: email.present ? email.value : this.email,
        addressLine1:
            addressLine1.present ? addressLine1.value : this.addressLine1,
        addressLine2:
            addressLine2.present ? addressLine2.value : this.addressLine2,
        city: city.present ? city.value : this.city,
        stateRegion: stateRegion.present ? stateRegion.value : this.stateRegion,
        postalCode: postalCode.present ? postalCode.value : this.postalCode,
        countryCode: countryCode.present ? countryCode.value : this.countryCode,
        notes: notes.present ? notes.value : this.notes,
        isArchived: isArchived ?? this.isArchived,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  CustomerRow copyWithCompanion(CustomersTableCompanion data) {
    return CustomerRow(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      displayName:
          data.displayName.present ? data.displayName.value : this.displayName,
      phone: data.phone.present ? data.phone.value : this.phone,
      email: data.email.present ? data.email.value : this.email,
      addressLine1: data.addressLine1.present
          ? data.addressLine1.value
          : this.addressLine1,
      addressLine2: data.addressLine2.present
          ? data.addressLine2.value
          : this.addressLine2,
      city: data.city.present ? data.city.value : this.city,
      stateRegion:
          data.stateRegion.present ? data.stateRegion.value : this.stateRegion,
      postalCode:
          data.postalCode.present ? data.postalCode.value : this.postalCode,
      countryCode:
          data.countryCode.present ? data.countryCode.value : this.countryCode,
      notes: data.notes.present ? data.notes.value : this.notes,
      isArchived:
          data.isArchived.present ? data.isArchived.value : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('displayName: $displayName, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('addressLine1: $addressLine1, ')
          ..write('addressLine2: $addressLine2, ')
          ..write('city: $city, ')
          ..write('stateRegion: $stateRegion, ')
          ..write('postalCode: $postalCode, ')
          ..write('countryCode: $countryCode, ')
          ..write('notes: $notes, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      businessId,
      displayName,
      phone,
      email,
      addressLine1,
      addressLine2,
      city,
      stateRegion,
      postalCode,
      countryCode,
      notes,
      isArchived,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.displayName == this.displayName &&
          other.phone == this.phone &&
          other.email == this.email &&
          other.addressLine1 == this.addressLine1 &&
          other.addressLine2 == this.addressLine2 &&
          other.city == this.city &&
          other.stateRegion == this.stateRegion &&
          other.postalCode == this.postalCode &&
          other.countryCode == this.countryCode &&
          other.notes == this.notes &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CustomersTableCompanion extends UpdateCompanion<CustomerRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> displayName;
  final Value<String?> phone;
  final Value<String?> email;
  final Value<String?> addressLine1;
  final Value<String?> addressLine2;
  final Value<String?> city;
  final Value<String?> stateRegion;
  final Value<String?> postalCode;
  final Value<String?> countryCode;
  final Value<String?> notes;
  final Value<bool> isArchived;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const CustomersTableCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.addressLine1 = const Value.absent(),
    this.addressLine2 = const Value.absent(),
    this.city = const Value.absent(),
    this.stateRegion = const Value.absent(),
    this.postalCode = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.notes = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomersTableCompanion.insert({
    required String id,
    required String businessId,
    required String displayName,
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.addressLine1 = const Value.absent(),
    this.addressLine2 = const Value.absent(),
    this.city = const Value.absent(),
    this.stateRegion = const Value.absent(),
    this.postalCode = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.notes = const Value.absent(),
    this.isArchived = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        displayName = Value(displayName),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<CustomerRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? displayName,
    Expression<String>? phone,
    Expression<String>? email,
    Expression<String>? addressLine1,
    Expression<String>? addressLine2,
    Expression<String>? city,
    Expression<String>? stateRegion,
    Expression<String>? postalCode,
    Expression<String>? countryCode,
    Expression<String>? notes,
    Expression<bool>? isArchived,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (displayName != null) 'display_name': displayName,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (addressLine1 != null) 'address_line1': addressLine1,
      if (addressLine2 != null) 'address_line2': addressLine2,
      if (city != null) 'city': city,
      if (stateRegion != null) 'state_region': stateRegion,
      if (postalCode != null) 'postal_code': postalCode,
      if (countryCode != null) 'country_code': countryCode,
      if (notes != null) 'notes': notes,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomersTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? displayName,
      Value<String?>? phone,
      Value<String?>? email,
      Value<String?>? addressLine1,
      Value<String?>? addressLine2,
      Value<String?>? city,
      Value<String?>? stateRegion,
      Value<String?>? postalCode,
      Value<String?>? countryCode,
      Value<String?>? notes,
      Value<bool>? isArchived,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int>? rowid}) {
    return CustomersTableCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      displayName: displayName ?? this.displayName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      stateRegion: stateRegion ?? this.stateRegion,
      postalCode: postalCode ?? this.postalCode,
      countryCode: countryCode ?? this.countryCode,
      notes: notes ?? this.notes,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (addressLine1.present) {
      map['address_line1'] = Variable<String>(addressLine1.value);
    }
    if (addressLine2.present) {
      map['address_line2'] = Variable<String>(addressLine2.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (stateRegion.present) {
      map['state_region'] = Variable<String>(stateRegion.value);
    }
    if (postalCode.present) {
      map['postal_code'] = Variable<String>(postalCode.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersTableCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('displayName: $displayName, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('addressLine1: $addressLine1, ')
          ..write('addressLine2: $addressLine2, ')
          ..write('city: $city, ')
          ..write('stateRegion: $stateRegion, ')
          ..write('postalCode: $postalCode, ')
          ..write('countryCode: $countryCode, ')
          ..write('notes: $notes, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductsServicesTableTable extends ProductsServicesTable
    with TableInfo<$ProductsServicesTableTable, ProductServiceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsServicesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL REFERENCES business_profile(id) ON DELETE RESTRICT');
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _unitLabelMeta =
      const VerificationMeta('unitLabel');
  @override
  late final GeneratedColumn<String> unitLabel = GeneratedColumn<String>(
      'unit_label', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('service'));
  static const VerificationMeta _defaultUnitPricePaiseMeta =
      const VerificationMeta('defaultUnitPricePaise');
  @override
  late final GeneratedColumn<int> defaultUnitPricePaise = GeneratedColumn<int>(
      'default_unit_price_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('service'));
  static const VerificationMeta _isArchivedMeta =
      const VerificationMeta('isArchived');
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
      'is_archived', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_archived" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        name,
        description,
        unitLabel,
        defaultUnitPricePaise,
        kind,
        isArchived,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products_services';
  @override
  VerificationContext validateIntegrity(Insertable<ProductServiceRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('unit_label')) {
      context.handle(_unitLabelMeta,
          unitLabel.isAcceptableOrUnknown(data['unit_label']!, _unitLabelMeta));
    }
    if (data.containsKey('default_unit_price_paise')) {
      context.handle(
          _defaultUnitPricePaiseMeta,
          defaultUnitPricePaise.isAcceptableOrUnknown(
              data['default_unit_price_paise']!, _defaultUnitPricePaiseMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    }
    if (data.containsKey('is_archived')) {
      context.handle(
          _isArchivedMeta,
          isArchived.isAcceptableOrUnknown(
              data['is_archived']!, _isArchivedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductServiceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductServiceRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description']),
      unitLabel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unit_label'])!,
      defaultUnitPricePaise: attachedDatabase.typeMapping.read(DriftSqlType.int,
          data['${effectivePrefix}default_unit_price_paise'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      isArchived: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_archived'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ProductsServicesTableTable createAlias(String alias) {
    return $ProductsServicesTableTable(attachedDatabase, alias);
  }
}

class ProductServiceRow extends DataClass
    implements Insertable<ProductServiceRow> {
  final String id;
  final String businessId;
  final String name;
  final String? description;
  final String unitLabel;
  final int defaultUnitPricePaise;
  final String kind;
  final bool isArchived;
  final int createdAt;
  final int updatedAt;
  const ProductServiceRow(
      {required this.id,
      required this.businessId,
      required this.name,
      this.description,
      required this.unitLabel,
      required this.defaultUnitPricePaise,
      required this.kind,
      required this.isArchived,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['unit_label'] = Variable<String>(unitLabel);
    map['default_unit_price_paise'] = Variable<int>(defaultUnitPricePaise);
    map['kind'] = Variable<String>(kind);
    map['is_archived'] = Variable<bool>(isArchived);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ProductsServicesTableCompanion toCompanion(bool nullToAbsent) {
    return ProductsServicesTableCompanion(
      id: Value(id),
      businessId: Value(businessId),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      unitLabel: Value(unitLabel),
      defaultUnitPricePaise: Value(defaultUnitPricePaise),
      kind: Value(kind),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProductServiceRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductServiceRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      unitLabel: serializer.fromJson<String>(json['unitLabel']),
      defaultUnitPricePaise:
          serializer.fromJson<int>(json['defaultUnitPricePaise']),
      kind: serializer.fromJson<String>(json['kind']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'unitLabel': serializer.toJson<String>(unitLabel),
      'defaultUnitPricePaise': serializer.toJson<int>(defaultUnitPricePaise),
      'kind': serializer.toJson<String>(kind),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  ProductServiceRow copyWith(
          {String? id,
          String? businessId,
          String? name,
          Value<String?> description = const Value.absent(),
          String? unitLabel,
          int? defaultUnitPricePaise,
          String? kind,
          bool? isArchived,
          int? createdAt,
          int? updatedAt}) =>
      ProductServiceRow(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        name: name ?? this.name,
        description: description.present ? description.value : this.description,
        unitLabel: unitLabel ?? this.unitLabel,
        defaultUnitPricePaise:
            defaultUnitPricePaise ?? this.defaultUnitPricePaise,
        kind: kind ?? this.kind,
        isArchived: isArchived ?? this.isArchived,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  ProductServiceRow copyWithCompanion(ProductsServicesTableCompanion data) {
    return ProductServiceRow(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      name: data.name.present ? data.name.value : this.name,
      description:
          data.description.present ? data.description.value : this.description,
      unitLabel: data.unitLabel.present ? data.unitLabel.value : this.unitLabel,
      defaultUnitPricePaise: data.defaultUnitPricePaise.present
          ? data.defaultUnitPricePaise.value
          : this.defaultUnitPricePaise,
      kind: data.kind.present ? data.kind.value : this.kind,
      isArchived:
          data.isArchived.present ? data.isArchived.value : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductServiceRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('unitLabel: $unitLabel, ')
          ..write('defaultUnitPricePaise: $defaultUnitPricePaise, ')
          ..write('kind: $kind, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, businessId, name, description, unitLabel,
      defaultUnitPricePaise, kind, isArchived, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductServiceRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.name == this.name &&
          other.description == this.description &&
          other.unitLabel == this.unitLabel &&
          other.defaultUnitPricePaise == this.defaultUnitPricePaise &&
          other.kind == this.kind &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProductsServicesTableCompanion
    extends UpdateCompanion<ProductServiceRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> name;
  final Value<String?> description;
  final Value<String> unitLabel;
  final Value<int> defaultUnitPricePaise;
  final Value<String> kind;
  final Value<bool> isArchived;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ProductsServicesTableCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.unitLabel = const Value.absent(),
    this.defaultUnitPricePaise = const Value.absent(),
    this.kind = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductsServicesTableCompanion.insert({
    required String id,
    required String businessId,
    required String name,
    this.description = const Value.absent(),
    this.unitLabel = const Value.absent(),
    this.defaultUnitPricePaise = const Value.absent(),
    this.kind = const Value.absent(),
    this.isArchived = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        name = Value(name),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<ProductServiceRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? unitLabel,
    Expression<int>? defaultUnitPricePaise,
    Expression<String>? kind,
    Expression<bool>? isArchived,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (unitLabel != null) 'unit_label': unitLabel,
      if (defaultUnitPricePaise != null)
        'default_unit_price_paise': defaultUnitPricePaise,
      if (kind != null) 'kind': kind,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductsServicesTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? name,
      Value<String?>? description,
      Value<String>? unitLabel,
      Value<int>? defaultUnitPricePaise,
      Value<String>? kind,
      Value<bool>? isArchived,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int>? rowid}) {
    return ProductsServicesTableCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      description: description ?? this.description,
      unitLabel: unitLabel ?? this.unitLabel,
      defaultUnitPricePaise:
          defaultUnitPricePaise ?? this.defaultUnitPricePaise,
      kind: kind ?? this.kind,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (unitLabel.present) {
      map['unit_label'] = Variable<String>(unitLabel.value);
    }
    if (defaultUnitPricePaise.present) {
      map['default_unit_price_paise'] =
          Variable<int>(defaultUnitPricePaise.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsServicesTableCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('unitLabel: $unitLabel, ')
          ..write('defaultUnitPricePaise: $defaultUnitPricePaise, ')
          ..write('kind: $kind, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvoicesTableTable extends InvoicesTable
    with TableInfo<$InvoicesTableTable, InvoiceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoicesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL REFERENCES business_profile(id) ON DELETE RESTRICT');
  static const VerificationMeta _customerIdMeta =
      const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
      'customer_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NULL REFERENCES customers(id) ON DELETE SET NULL');
  static const VerificationMeta _correctsInvoiceIdMeta =
      const VerificationMeta('correctsInvoiceId');
  @override
  late final GeneratedColumn<String> correctsInvoiceId =
      GeneratedColumn<String>(
          'corrects_invoice_id', aliasedName, true,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          $customConstraints:
              'NULL REFERENCES invoices(id) ON DELETE RESTRICT');
  static const VerificationMeta _invoiceNumberMeta =
      const VerificationMeta('invoiceNumber');
  @override
  late final GeneratedColumn<String> invoiceNumber = GeneratedColumn<String>(
      'invoice_number', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sequenceNumberMeta =
      const VerificationMeta('sequenceNumber');
  @override
  late final GeneratedColumn<int> sequenceNumber = GeneratedColumn<int>(
      'sequence_number', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('draft'));
  static const VerificationMeta _invoiceDateMeta =
      const VerificationMeta('invoiceDate');
  @override
  late final GeneratedColumn<String> invoiceDate = GeneratedColumn<String>(
      'invoice_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dueDateMeta =
      const VerificationMeta('dueDate');
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
      'due_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _currencyCodeMeta =
      const VerificationMeta('currencyCode');
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
      'currency_code', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('INR'));
  static const VerificationMeta _sellerNameSnapshotMeta =
      const VerificationMeta('sellerNameSnapshot');
  @override
  late final GeneratedColumn<String> sellerNameSnapshot =
      GeneratedColumn<String>('seller_name_snapshot', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant(''));
  static const VerificationMeta _sellerPhoneSnapshotMeta =
      const VerificationMeta('sellerPhoneSnapshot');
  @override
  late final GeneratedColumn<String> sellerPhoneSnapshot =
      GeneratedColumn<String>('seller_phone_snapshot', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sellerEmailSnapshotMeta =
      const VerificationMeta('sellerEmailSnapshot');
  @override
  late final GeneratedColumn<String> sellerEmailSnapshot =
      GeneratedColumn<String>('seller_email_snapshot', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sellerAddressSnapshotMeta =
      const VerificationMeta('sellerAddressSnapshot');
  @override
  late final GeneratedColumn<String> sellerAddressSnapshot =
      GeneratedColumn<String>('seller_address_snapshot', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _customerNameSnapshotMeta =
      const VerificationMeta('customerNameSnapshot');
  @override
  late final GeneratedColumn<String> customerNameSnapshot =
      GeneratedColumn<String>('customer_name_snapshot', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _customerPhoneSnapshotMeta =
      const VerificationMeta('customerPhoneSnapshot');
  @override
  late final GeneratedColumn<String> customerPhoneSnapshot =
      GeneratedColumn<String>('customer_phone_snapshot', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _customerEmailSnapshotMeta =
      const VerificationMeta('customerEmailSnapshot');
  @override
  late final GeneratedColumn<String> customerEmailSnapshot =
      GeneratedColumn<String>('customer_email_snapshot', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _customerAddressSnapshotMeta =
      const VerificationMeta('customerAddressSnapshot');
  @override
  late final GeneratedColumn<String> customerAddressSnapshot =
      GeneratedColumn<String>('customer_address_snapshot', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _termsSnapshotMeta =
      const VerificationMeta('termsSnapshot');
  @override
  late final GeneratedColumn<String> termsSnapshot = GeneratedColumn<String>(
      'terms_snapshot', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _subtotalPaiseMeta =
      const VerificationMeta('subtotalPaise');
  @override
  late final GeneratedColumn<int> subtotalPaise = GeneratedColumn<int>(
      'subtotal_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _itemDiscountTotalPaiseMeta =
      const VerificationMeta('itemDiscountTotalPaise');
  @override
  late final GeneratedColumn<int> itemDiscountTotalPaise = GeneratedColumn<int>(
      'item_discount_total_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _invoiceDiscountTypeMeta =
      const VerificationMeta('invoiceDiscountType');
  @override
  late final GeneratedColumn<String> invoiceDiscountType =
      GeneratedColumn<String>('invoice_discount_type', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('none'));
  static const VerificationMeta _invoiceDiscountInputPaiseMeta =
      const VerificationMeta('invoiceDiscountInputPaise');
  @override
  late final GeneratedColumn<int> invoiceDiscountInputPaise =
      GeneratedColumn<int>('invoice_discount_input_paise', aliasedName, true,
          type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _invoiceDiscountRateBpsMeta =
      const VerificationMeta('invoiceDiscountRateBps');
  @override
  late final GeneratedColumn<int> invoiceDiscountRateBps = GeneratedColumn<int>(
      'invoice_discount_rate_bps', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _invoiceDiscountPaiseMeta =
      const VerificationMeta('invoiceDiscountPaise');
  @override
  late final GeneratedColumn<int> invoiceDiscountPaise = GeneratedColumn<int>(
      'invoice_discount_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _chargesTotalPaiseMeta =
      const VerificationMeta('chargesTotalPaise');
  @override
  late final GeneratedColumn<int> chargesTotalPaise = GeneratedColumn<int>(
      'charges_total_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _taxTotalPaiseMeta =
      const VerificationMeta('taxTotalPaise');
  @override
  late final GeneratedColumn<int> taxTotalPaise = GeneratedColumn<int>(
      'tax_total_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _roundingAdjustmentPaiseMeta =
      const VerificationMeta('roundingAdjustmentPaise');
  @override
  late final GeneratedColumn<int> roundingAdjustmentPaise =
      GeneratedColumn<int>('rounding_adjustment_paise', aliasedName, false,
          type: DriftSqlType.int,
          requiredDuringInsert: false,
          defaultValue: const Constant(0));
  static const VerificationMeta _grandTotalPaiseMeta =
      const VerificationMeta('grandTotalPaise');
  @override
  late final GeneratedColumn<int> grandTotalPaise = GeneratedColumn<int>(
      'grand_total_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _taxModeMeta =
      const VerificationMeta('taxMode');
  @override
  late final GeneratedColumn<String> taxMode = GeneratedColumn<String>(
      'tax_mode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('none'));
  static const VerificationMeta _placeOfSupplyCodeMeta =
      const VerificationMeta('placeOfSupplyCode');
  @override
  late final GeneratedColumn<String> placeOfSupplyCode =
      GeneratedColumn<String>('place_of_supply_code', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cancelledAtMeta =
      const VerificationMeta('cancelledAt');
  @override
  late final GeneratedColumn<int> cancelledAt = GeneratedColumn<int>(
      'cancelled_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _cancellationReasonMeta =
      const VerificationMeta('cancellationReason');
  @override
  late final GeneratedColumn<String> cancellationReason =
      GeneratedColumn<String>('cancellation_reason', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _issuedAtMeta =
      const VerificationMeta('issuedAt');
  @override
  late final GeneratedColumn<int> issuedAt = GeneratedColumn<int>(
      'issued_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _sellerGstinSnapshotMeta =
      const VerificationMeta('sellerGstinSnapshot');
  @override
  late final GeneratedColumn<String> sellerGstinSnapshot =
      GeneratedColumn<String>('seller_gstin_snapshot', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _customerGstinSnapshotMeta =
      const VerificationMeta('customerGstinSnapshot');
  @override
  late final GeneratedColumn<String> customerGstinSnapshot =
      GeneratedColumn<String>('customer_gstin_snapshot', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _signatureImageSnapshotMeta =
      const VerificationMeta('signatureImageSnapshot');
  @override
  late final GeneratedColumn<String> signatureImageSnapshot =
      GeneratedColumn<String>('signature_image_snapshot', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        customerId,
        correctsInvoiceId,
        invoiceNumber,
        sequenceNumber,
        status,
        invoiceDate,
        dueDate,
        currencyCode,
        sellerNameSnapshot,
        sellerPhoneSnapshot,
        sellerEmailSnapshot,
        sellerAddressSnapshot,
        customerNameSnapshot,
        customerPhoneSnapshot,
        customerEmailSnapshot,
        customerAddressSnapshot,
        termsSnapshot,
        subtotalPaise,
        itemDiscountTotalPaise,
        invoiceDiscountType,
        invoiceDiscountInputPaise,
        invoiceDiscountRateBps,
        invoiceDiscountPaise,
        chargesTotalPaise,
        taxTotalPaise,
        roundingAdjustmentPaise,
        grandTotalPaise,
        taxMode,
        placeOfSupplyCode,
        cancelledAt,
        cancellationReason,
        issuedAt,
        sellerGstinSnapshot,
        customerGstinSnapshot,
        signatureImageSnapshot,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoices';
  @override
  VerificationContext validateIntegrity(Insertable<InvoiceRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
          _customerIdMeta,
          customerId.isAcceptableOrUnknown(
              data['customer_id']!, _customerIdMeta));
    }
    if (data.containsKey('corrects_invoice_id')) {
      context.handle(
          _correctsInvoiceIdMeta,
          correctsInvoiceId.isAcceptableOrUnknown(
              data['corrects_invoice_id']!, _correctsInvoiceIdMeta));
    }
    if (data.containsKey('invoice_number')) {
      context.handle(
          _invoiceNumberMeta,
          invoiceNumber.isAcceptableOrUnknown(
              data['invoice_number']!, _invoiceNumberMeta));
    }
    if (data.containsKey('sequence_number')) {
      context.handle(
          _sequenceNumberMeta,
          sequenceNumber.isAcceptableOrUnknown(
              data['sequence_number']!, _sequenceNumberMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('invoice_date')) {
      context.handle(
          _invoiceDateMeta,
          invoiceDate.isAcceptableOrUnknown(
              data['invoice_date']!, _invoiceDateMeta));
    } else if (isInserting) {
      context.missing(_invoiceDateMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(_dueDateMeta,
          dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta));
    }
    if (data.containsKey('currency_code')) {
      context.handle(
          _currencyCodeMeta,
          currencyCode.isAcceptableOrUnknown(
              data['currency_code']!, _currencyCodeMeta));
    }
    if (data.containsKey('seller_name_snapshot')) {
      context.handle(
          _sellerNameSnapshotMeta,
          sellerNameSnapshot.isAcceptableOrUnknown(
              data['seller_name_snapshot']!, _sellerNameSnapshotMeta));
    }
    if (data.containsKey('seller_phone_snapshot')) {
      context.handle(
          _sellerPhoneSnapshotMeta,
          sellerPhoneSnapshot.isAcceptableOrUnknown(
              data['seller_phone_snapshot']!, _sellerPhoneSnapshotMeta));
    }
    if (data.containsKey('seller_email_snapshot')) {
      context.handle(
          _sellerEmailSnapshotMeta,
          sellerEmailSnapshot.isAcceptableOrUnknown(
              data['seller_email_snapshot']!, _sellerEmailSnapshotMeta));
    }
    if (data.containsKey('seller_address_snapshot')) {
      context.handle(
          _sellerAddressSnapshotMeta,
          sellerAddressSnapshot.isAcceptableOrUnknown(
              data['seller_address_snapshot']!, _sellerAddressSnapshotMeta));
    }
    if (data.containsKey('customer_name_snapshot')) {
      context.handle(
          _customerNameSnapshotMeta,
          customerNameSnapshot.isAcceptableOrUnknown(
              data['customer_name_snapshot']!, _customerNameSnapshotMeta));
    } else if (isInserting) {
      context.missing(_customerNameSnapshotMeta);
    }
    if (data.containsKey('customer_phone_snapshot')) {
      context.handle(
          _customerPhoneSnapshotMeta,
          customerPhoneSnapshot.isAcceptableOrUnknown(
              data['customer_phone_snapshot']!, _customerPhoneSnapshotMeta));
    }
    if (data.containsKey('customer_email_snapshot')) {
      context.handle(
          _customerEmailSnapshotMeta,
          customerEmailSnapshot.isAcceptableOrUnknown(
              data['customer_email_snapshot']!, _customerEmailSnapshotMeta));
    }
    if (data.containsKey('customer_address_snapshot')) {
      context.handle(
          _customerAddressSnapshotMeta,
          customerAddressSnapshot.isAcceptableOrUnknown(
              data['customer_address_snapshot']!,
              _customerAddressSnapshotMeta));
    }
    if (data.containsKey('terms_snapshot')) {
      context.handle(
          _termsSnapshotMeta,
          termsSnapshot.isAcceptableOrUnknown(
              data['terms_snapshot']!, _termsSnapshotMeta));
    }
    if (data.containsKey('subtotal_paise')) {
      context.handle(
          _subtotalPaiseMeta,
          subtotalPaise.isAcceptableOrUnknown(
              data['subtotal_paise']!, _subtotalPaiseMeta));
    }
    if (data.containsKey('item_discount_total_paise')) {
      context.handle(
          _itemDiscountTotalPaiseMeta,
          itemDiscountTotalPaise.isAcceptableOrUnknown(
              data['item_discount_total_paise']!, _itemDiscountTotalPaiseMeta));
    }
    if (data.containsKey('invoice_discount_type')) {
      context.handle(
          _invoiceDiscountTypeMeta,
          invoiceDiscountType.isAcceptableOrUnknown(
              data['invoice_discount_type']!, _invoiceDiscountTypeMeta));
    }
    if (data.containsKey('invoice_discount_input_paise')) {
      context.handle(
          _invoiceDiscountInputPaiseMeta,
          invoiceDiscountInputPaise.isAcceptableOrUnknown(
              data['invoice_discount_input_paise']!,
              _invoiceDiscountInputPaiseMeta));
    }
    if (data.containsKey('invoice_discount_rate_bps')) {
      context.handle(
          _invoiceDiscountRateBpsMeta,
          invoiceDiscountRateBps.isAcceptableOrUnknown(
              data['invoice_discount_rate_bps']!, _invoiceDiscountRateBpsMeta));
    }
    if (data.containsKey('invoice_discount_paise')) {
      context.handle(
          _invoiceDiscountPaiseMeta,
          invoiceDiscountPaise.isAcceptableOrUnknown(
              data['invoice_discount_paise']!, _invoiceDiscountPaiseMeta));
    }
    if (data.containsKey('charges_total_paise')) {
      context.handle(
          _chargesTotalPaiseMeta,
          chargesTotalPaise.isAcceptableOrUnknown(
              data['charges_total_paise']!, _chargesTotalPaiseMeta));
    }
    if (data.containsKey('tax_total_paise')) {
      context.handle(
          _taxTotalPaiseMeta,
          taxTotalPaise.isAcceptableOrUnknown(
              data['tax_total_paise']!, _taxTotalPaiseMeta));
    }
    if (data.containsKey('rounding_adjustment_paise')) {
      context.handle(
          _roundingAdjustmentPaiseMeta,
          roundingAdjustmentPaise.isAcceptableOrUnknown(
              data['rounding_adjustment_paise']!,
              _roundingAdjustmentPaiseMeta));
    }
    if (data.containsKey('grand_total_paise')) {
      context.handle(
          _grandTotalPaiseMeta,
          grandTotalPaise.isAcceptableOrUnknown(
              data['grand_total_paise']!, _grandTotalPaiseMeta));
    }
    if (data.containsKey('tax_mode')) {
      context.handle(_taxModeMeta,
          taxMode.isAcceptableOrUnknown(data['tax_mode']!, _taxModeMeta));
    }
    if (data.containsKey('place_of_supply_code')) {
      context.handle(
          _placeOfSupplyCodeMeta,
          placeOfSupplyCode.isAcceptableOrUnknown(
              data['place_of_supply_code']!, _placeOfSupplyCodeMeta));
    }
    if (data.containsKey('cancelled_at')) {
      context.handle(
          _cancelledAtMeta,
          cancelledAt.isAcceptableOrUnknown(
              data['cancelled_at']!, _cancelledAtMeta));
    }
    if (data.containsKey('cancellation_reason')) {
      context.handle(
          _cancellationReasonMeta,
          cancellationReason.isAcceptableOrUnknown(
              data['cancellation_reason']!, _cancellationReasonMeta));
    }
    if (data.containsKey('issued_at')) {
      context.handle(_issuedAtMeta,
          issuedAt.isAcceptableOrUnknown(data['issued_at']!, _issuedAtMeta));
    }
    if (data.containsKey('seller_gstin_snapshot')) {
      context.handle(
          _sellerGstinSnapshotMeta,
          sellerGstinSnapshot.isAcceptableOrUnknown(
              data['seller_gstin_snapshot']!, _sellerGstinSnapshotMeta));
    }
    if (data.containsKey('customer_gstin_snapshot')) {
      context.handle(
          _customerGstinSnapshotMeta,
          customerGstinSnapshot.isAcceptableOrUnknown(
              data['customer_gstin_snapshot']!, _customerGstinSnapshotMeta));
    }
    if (data.containsKey('signature_image_snapshot')) {
      context.handle(
          _signatureImageSnapshotMeta,
          signatureImageSnapshot.isAcceptableOrUnknown(
              data['signature_image_snapshot']!, _signatureImageSnapshotMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InvoiceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvoiceRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      customerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}customer_id']),
      correctsInvoiceId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}corrects_invoice_id']),
      invoiceNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invoice_number']),
      sequenceNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sequence_number']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      invoiceDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invoice_date'])!,
      dueDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}due_date']),
      currencyCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency_code'])!,
      sellerNameSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}seller_name_snapshot'])!,
      sellerPhoneSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}seller_phone_snapshot']),
      sellerEmailSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}seller_email_snapshot']),
      sellerAddressSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}seller_address_snapshot']),
      customerNameSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}customer_name_snapshot'])!,
      customerPhoneSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}customer_phone_snapshot']),
      customerEmailSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}customer_email_snapshot']),
      customerAddressSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}customer_address_snapshot']),
      termsSnapshot: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}terms_snapshot']),
      subtotalPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}subtotal_paise'])!,
      itemDiscountTotalPaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}item_discount_total_paise'])!,
      invoiceDiscountType: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}invoice_discount_type'])!,
      invoiceDiscountInputPaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}invoice_discount_input_paise']),
      invoiceDiscountRateBps: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}invoice_discount_rate_bps']),
      invoiceDiscountPaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}invoice_discount_paise'])!,
      chargesTotalPaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}charges_total_paise'])!,
      taxTotalPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}tax_total_paise'])!,
      roundingAdjustmentPaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}rounding_adjustment_paise'])!,
      grandTotalPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}grand_total_paise'])!,
      taxMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tax_mode'])!,
      placeOfSupplyCode: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}place_of_supply_code']),
      cancelledAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cancelled_at']),
      cancellationReason: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}cancellation_reason']),
      issuedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}issued_at']),
      sellerGstinSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}seller_gstin_snapshot']),
      customerGstinSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}customer_gstin_snapshot']),
      signatureImageSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}signature_image_snapshot']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $InvoicesTableTable createAlias(String alias) {
    return $InvoicesTableTable(attachedDatabase, alias);
  }
}

class InvoiceRow extends DataClass implements Insertable<InvoiceRow> {
  final String id;
  final String businessId;
  final String? customerId;
  final String? correctsInvoiceId;
  final String? invoiceNumber;
  final int? sequenceNumber;
  final String status;
  final String invoiceDate;
  final String? dueDate;
  final String currencyCode;
  final String sellerNameSnapshot;
  final String? sellerPhoneSnapshot;
  final String? sellerEmailSnapshot;
  final String? sellerAddressSnapshot;
  final String customerNameSnapshot;
  final String? customerPhoneSnapshot;
  final String? customerEmailSnapshot;
  final String? customerAddressSnapshot;
  final String? termsSnapshot;
  final int subtotalPaise;
  final int itemDiscountTotalPaise;
  final String invoiceDiscountType;
  final int? invoiceDiscountInputPaise;
  final int? invoiceDiscountRateBps;
  final int invoiceDiscountPaise;
  final int chargesTotalPaise;
  final int taxTotalPaise;
  final int roundingAdjustmentPaise;
  final int grandTotalPaise;
  final String taxMode;
  final String? placeOfSupplyCode;
  final int? cancelledAt;
  final String? cancellationReason;
  final int? issuedAt;
  final String? sellerGstinSnapshot;
  final String? customerGstinSnapshot;
  final String? signatureImageSnapshot;
  final int createdAt;
  final int updatedAt;
  const InvoiceRow(
      {required this.id,
      required this.businessId,
      this.customerId,
      this.correctsInvoiceId,
      this.invoiceNumber,
      this.sequenceNumber,
      required this.status,
      required this.invoiceDate,
      this.dueDate,
      required this.currencyCode,
      required this.sellerNameSnapshot,
      this.sellerPhoneSnapshot,
      this.sellerEmailSnapshot,
      this.sellerAddressSnapshot,
      required this.customerNameSnapshot,
      this.customerPhoneSnapshot,
      this.customerEmailSnapshot,
      this.customerAddressSnapshot,
      this.termsSnapshot,
      required this.subtotalPaise,
      required this.itemDiscountTotalPaise,
      required this.invoiceDiscountType,
      this.invoiceDiscountInputPaise,
      this.invoiceDiscountRateBps,
      required this.invoiceDiscountPaise,
      required this.chargesTotalPaise,
      required this.taxTotalPaise,
      required this.roundingAdjustmentPaise,
      required this.grandTotalPaise,
      required this.taxMode,
      this.placeOfSupplyCode,
      this.cancelledAt,
      this.cancellationReason,
      this.issuedAt,
      this.sellerGstinSnapshot,
      this.customerGstinSnapshot,
      this.signatureImageSnapshot,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    if (!nullToAbsent || correctsInvoiceId != null) {
      map['corrects_invoice_id'] = Variable<String>(correctsInvoiceId);
    }
    if (!nullToAbsent || invoiceNumber != null) {
      map['invoice_number'] = Variable<String>(invoiceNumber);
    }
    if (!nullToAbsent || sequenceNumber != null) {
      map['sequence_number'] = Variable<int>(sequenceNumber);
    }
    map['status'] = Variable<String>(status);
    map['invoice_date'] = Variable<String>(invoiceDate);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(dueDate);
    }
    map['currency_code'] = Variable<String>(currencyCode);
    map['seller_name_snapshot'] = Variable<String>(sellerNameSnapshot);
    if (!nullToAbsent || sellerPhoneSnapshot != null) {
      map['seller_phone_snapshot'] = Variable<String>(sellerPhoneSnapshot);
    }
    if (!nullToAbsent || sellerEmailSnapshot != null) {
      map['seller_email_snapshot'] = Variable<String>(sellerEmailSnapshot);
    }
    if (!nullToAbsent || sellerAddressSnapshot != null) {
      map['seller_address_snapshot'] = Variable<String>(sellerAddressSnapshot);
    }
    map['customer_name_snapshot'] = Variable<String>(customerNameSnapshot);
    if (!nullToAbsent || customerPhoneSnapshot != null) {
      map['customer_phone_snapshot'] = Variable<String>(customerPhoneSnapshot);
    }
    if (!nullToAbsent || customerEmailSnapshot != null) {
      map['customer_email_snapshot'] = Variable<String>(customerEmailSnapshot);
    }
    if (!nullToAbsent || customerAddressSnapshot != null) {
      map['customer_address_snapshot'] =
          Variable<String>(customerAddressSnapshot);
    }
    if (!nullToAbsent || termsSnapshot != null) {
      map['terms_snapshot'] = Variable<String>(termsSnapshot);
    }
    map['subtotal_paise'] = Variable<int>(subtotalPaise);
    map['item_discount_total_paise'] = Variable<int>(itemDiscountTotalPaise);
    map['invoice_discount_type'] = Variable<String>(invoiceDiscountType);
    if (!nullToAbsent || invoiceDiscountInputPaise != null) {
      map['invoice_discount_input_paise'] =
          Variable<int>(invoiceDiscountInputPaise);
    }
    if (!nullToAbsent || invoiceDiscountRateBps != null) {
      map['invoice_discount_rate_bps'] = Variable<int>(invoiceDiscountRateBps);
    }
    map['invoice_discount_paise'] = Variable<int>(invoiceDiscountPaise);
    map['charges_total_paise'] = Variable<int>(chargesTotalPaise);
    map['tax_total_paise'] = Variable<int>(taxTotalPaise);
    map['rounding_adjustment_paise'] = Variable<int>(roundingAdjustmentPaise);
    map['grand_total_paise'] = Variable<int>(grandTotalPaise);
    map['tax_mode'] = Variable<String>(taxMode);
    if (!nullToAbsent || placeOfSupplyCode != null) {
      map['place_of_supply_code'] = Variable<String>(placeOfSupplyCode);
    }
    if (!nullToAbsent || cancelledAt != null) {
      map['cancelled_at'] = Variable<int>(cancelledAt);
    }
    if (!nullToAbsent || cancellationReason != null) {
      map['cancellation_reason'] = Variable<String>(cancellationReason);
    }
    if (!nullToAbsent || issuedAt != null) {
      map['issued_at'] = Variable<int>(issuedAt);
    }
    if (!nullToAbsent || sellerGstinSnapshot != null) {
      map['seller_gstin_snapshot'] = Variable<String>(sellerGstinSnapshot);
    }
    if (!nullToAbsent || customerGstinSnapshot != null) {
      map['customer_gstin_snapshot'] = Variable<String>(customerGstinSnapshot);
    }
    if (!nullToAbsent || signatureImageSnapshot != null) {
      map['signature_image_snapshot'] =
          Variable<String>(signatureImageSnapshot);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  InvoicesTableCompanion toCompanion(bool nullToAbsent) {
    return InvoicesTableCompanion(
      id: Value(id),
      businessId: Value(businessId),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      correctsInvoiceId: correctsInvoiceId == null && nullToAbsent
          ? const Value.absent()
          : Value(correctsInvoiceId),
      invoiceNumber: invoiceNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceNumber),
      sequenceNumber: sequenceNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(sequenceNumber),
      status: Value(status),
      invoiceDate: Value(invoiceDate),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      currencyCode: Value(currencyCode),
      sellerNameSnapshot: Value(sellerNameSnapshot),
      sellerPhoneSnapshot: sellerPhoneSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(sellerPhoneSnapshot),
      sellerEmailSnapshot: sellerEmailSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(sellerEmailSnapshot),
      sellerAddressSnapshot: sellerAddressSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(sellerAddressSnapshot),
      customerNameSnapshot: Value(customerNameSnapshot),
      customerPhoneSnapshot: customerPhoneSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(customerPhoneSnapshot),
      customerEmailSnapshot: customerEmailSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(customerEmailSnapshot),
      customerAddressSnapshot: customerAddressSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(customerAddressSnapshot),
      termsSnapshot: termsSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(termsSnapshot),
      subtotalPaise: Value(subtotalPaise),
      itemDiscountTotalPaise: Value(itemDiscountTotalPaise),
      invoiceDiscountType: Value(invoiceDiscountType),
      invoiceDiscountInputPaise:
          invoiceDiscountInputPaise == null && nullToAbsent
              ? const Value.absent()
              : Value(invoiceDiscountInputPaise),
      invoiceDiscountRateBps: invoiceDiscountRateBps == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceDiscountRateBps),
      invoiceDiscountPaise: Value(invoiceDiscountPaise),
      chargesTotalPaise: Value(chargesTotalPaise),
      taxTotalPaise: Value(taxTotalPaise),
      roundingAdjustmentPaise: Value(roundingAdjustmentPaise),
      grandTotalPaise: Value(grandTotalPaise),
      taxMode: Value(taxMode),
      placeOfSupplyCode: placeOfSupplyCode == null && nullToAbsent
          ? const Value.absent()
          : Value(placeOfSupplyCode),
      cancelledAt: cancelledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(cancelledAt),
      cancellationReason: cancellationReason == null && nullToAbsent
          ? const Value.absent()
          : Value(cancellationReason),
      issuedAt: issuedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(issuedAt),
      sellerGstinSnapshot: sellerGstinSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(sellerGstinSnapshot),
      customerGstinSnapshot: customerGstinSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(customerGstinSnapshot),
      signatureImageSnapshot: signatureImageSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(signatureImageSnapshot),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory InvoiceRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvoiceRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      correctsInvoiceId:
          serializer.fromJson<String?>(json['correctsInvoiceId']),
      invoiceNumber: serializer.fromJson<String?>(json['invoiceNumber']),
      sequenceNumber: serializer.fromJson<int?>(json['sequenceNumber']),
      status: serializer.fromJson<String>(json['status']),
      invoiceDate: serializer.fromJson<String>(json['invoiceDate']),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
      currencyCode: serializer.fromJson<String>(json['currencyCode']),
      sellerNameSnapshot:
          serializer.fromJson<String>(json['sellerNameSnapshot']),
      sellerPhoneSnapshot:
          serializer.fromJson<String?>(json['sellerPhoneSnapshot']),
      sellerEmailSnapshot:
          serializer.fromJson<String?>(json['sellerEmailSnapshot']),
      sellerAddressSnapshot:
          serializer.fromJson<String?>(json['sellerAddressSnapshot']),
      customerNameSnapshot:
          serializer.fromJson<String>(json['customerNameSnapshot']),
      customerPhoneSnapshot:
          serializer.fromJson<String?>(json['customerPhoneSnapshot']),
      customerEmailSnapshot:
          serializer.fromJson<String?>(json['customerEmailSnapshot']),
      customerAddressSnapshot:
          serializer.fromJson<String?>(json['customerAddressSnapshot']),
      termsSnapshot: serializer.fromJson<String?>(json['termsSnapshot']),
      subtotalPaise: serializer.fromJson<int>(json['subtotalPaise']),
      itemDiscountTotalPaise:
          serializer.fromJson<int>(json['itemDiscountTotalPaise']),
      invoiceDiscountType:
          serializer.fromJson<String>(json['invoiceDiscountType']),
      invoiceDiscountInputPaise:
          serializer.fromJson<int?>(json['invoiceDiscountInputPaise']),
      invoiceDiscountRateBps:
          serializer.fromJson<int?>(json['invoiceDiscountRateBps']),
      invoiceDiscountPaise:
          serializer.fromJson<int>(json['invoiceDiscountPaise']),
      chargesTotalPaise: serializer.fromJson<int>(json['chargesTotalPaise']),
      taxTotalPaise: serializer.fromJson<int>(json['taxTotalPaise']),
      roundingAdjustmentPaise:
          serializer.fromJson<int>(json['roundingAdjustmentPaise']),
      grandTotalPaise: serializer.fromJson<int>(json['grandTotalPaise']),
      taxMode: serializer.fromJson<String>(json['taxMode']),
      placeOfSupplyCode:
          serializer.fromJson<String?>(json['placeOfSupplyCode']),
      cancelledAt: serializer.fromJson<int?>(json['cancelledAt']),
      cancellationReason:
          serializer.fromJson<String?>(json['cancellationReason']),
      issuedAt: serializer.fromJson<int?>(json['issuedAt']),
      sellerGstinSnapshot:
          serializer.fromJson<String?>(json['sellerGstinSnapshot']),
      customerGstinSnapshot:
          serializer.fromJson<String?>(json['customerGstinSnapshot']),
      signatureImageSnapshot:
          serializer.fromJson<String?>(json['signatureImageSnapshot']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'customerId': serializer.toJson<String?>(customerId),
      'correctsInvoiceId': serializer.toJson<String?>(correctsInvoiceId),
      'invoiceNumber': serializer.toJson<String?>(invoiceNumber),
      'sequenceNumber': serializer.toJson<int?>(sequenceNumber),
      'status': serializer.toJson<String>(status),
      'invoiceDate': serializer.toJson<String>(invoiceDate),
      'dueDate': serializer.toJson<String?>(dueDate),
      'currencyCode': serializer.toJson<String>(currencyCode),
      'sellerNameSnapshot': serializer.toJson<String>(sellerNameSnapshot),
      'sellerPhoneSnapshot': serializer.toJson<String?>(sellerPhoneSnapshot),
      'sellerEmailSnapshot': serializer.toJson<String?>(sellerEmailSnapshot),
      'sellerAddressSnapshot':
          serializer.toJson<String?>(sellerAddressSnapshot),
      'customerNameSnapshot': serializer.toJson<String>(customerNameSnapshot),
      'customerPhoneSnapshot':
          serializer.toJson<String?>(customerPhoneSnapshot),
      'customerEmailSnapshot':
          serializer.toJson<String?>(customerEmailSnapshot),
      'customerAddressSnapshot':
          serializer.toJson<String?>(customerAddressSnapshot),
      'termsSnapshot': serializer.toJson<String?>(termsSnapshot),
      'subtotalPaise': serializer.toJson<int>(subtotalPaise),
      'itemDiscountTotalPaise': serializer.toJson<int>(itemDiscountTotalPaise),
      'invoiceDiscountType': serializer.toJson<String>(invoiceDiscountType),
      'invoiceDiscountInputPaise':
          serializer.toJson<int?>(invoiceDiscountInputPaise),
      'invoiceDiscountRateBps': serializer.toJson<int?>(invoiceDiscountRateBps),
      'invoiceDiscountPaise': serializer.toJson<int>(invoiceDiscountPaise),
      'chargesTotalPaise': serializer.toJson<int>(chargesTotalPaise),
      'taxTotalPaise': serializer.toJson<int>(taxTotalPaise),
      'roundingAdjustmentPaise':
          serializer.toJson<int>(roundingAdjustmentPaise),
      'grandTotalPaise': serializer.toJson<int>(grandTotalPaise),
      'taxMode': serializer.toJson<String>(taxMode),
      'placeOfSupplyCode': serializer.toJson<String?>(placeOfSupplyCode),
      'cancelledAt': serializer.toJson<int?>(cancelledAt),
      'cancellationReason': serializer.toJson<String?>(cancellationReason),
      'issuedAt': serializer.toJson<int?>(issuedAt),
      'sellerGstinSnapshot': serializer.toJson<String?>(sellerGstinSnapshot),
      'customerGstinSnapshot':
          serializer.toJson<String?>(customerGstinSnapshot),
      'signatureImageSnapshot':
          serializer.toJson<String?>(signatureImageSnapshot),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  InvoiceRow copyWith(
          {String? id,
          String? businessId,
          Value<String?> customerId = const Value.absent(),
          Value<String?> correctsInvoiceId = const Value.absent(),
          Value<String?> invoiceNumber = const Value.absent(),
          Value<int?> sequenceNumber = const Value.absent(),
          String? status,
          String? invoiceDate,
          Value<String?> dueDate = const Value.absent(),
          String? currencyCode,
          String? sellerNameSnapshot,
          Value<String?> sellerPhoneSnapshot = const Value.absent(),
          Value<String?> sellerEmailSnapshot = const Value.absent(),
          Value<String?> sellerAddressSnapshot = const Value.absent(),
          String? customerNameSnapshot,
          Value<String?> customerPhoneSnapshot = const Value.absent(),
          Value<String?> customerEmailSnapshot = const Value.absent(),
          Value<String?> customerAddressSnapshot = const Value.absent(),
          Value<String?> termsSnapshot = const Value.absent(),
          int? subtotalPaise,
          int? itemDiscountTotalPaise,
          String? invoiceDiscountType,
          Value<int?> invoiceDiscountInputPaise = const Value.absent(),
          Value<int?> invoiceDiscountRateBps = const Value.absent(),
          int? invoiceDiscountPaise,
          int? chargesTotalPaise,
          int? taxTotalPaise,
          int? roundingAdjustmentPaise,
          int? grandTotalPaise,
          String? taxMode,
          Value<String?> placeOfSupplyCode = const Value.absent(),
          Value<int?> cancelledAt = const Value.absent(),
          Value<String?> cancellationReason = const Value.absent(),
          Value<int?> issuedAt = const Value.absent(),
          Value<String?> sellerGstinSnapshot = const Value.absent(),
          Value<String?> customerGstinSnapshot = const Value.absent(),
          Value<String?> signatureImageSnapshot = const Value.absent(),
          int? createdAt,
          int? updatedAt}) =>
      InvoiceRow(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        customerId: customerId.present ? customerId.value : this.customerId,
        correctsInvoiceId: correctsInvoiceId.present
            ? correctsInvoiceId.value
            : this.correctsInvoiceId,
        invoiceNumber:
            invoiceNumber.present ? invoiceNumber.value : this.invoiceNumber,
        sequenceNumber:
            sequenceNumber.present ? sequenceNumber.value : this.sequenceNumber,
        status: status ?? this.status,
        invoiceDate: invoiceDate ?? this.invoiceDate,
        dueDate: dueDate.present ? dueDate.value : this.dueDate,
        currencyCode: currencyCode ?? this.currencyCode,
        sellerNameSnapshot: sellerNameSnapshot ?? this.sellerNameSnapshot,
        sellerPhoneSnapshot: sellerPhoneSnapshot.present
            ? sellerPhoneSnapshot.value
            : this.sellerPhoneSnapshot,
        sellerEmailSnapshot: sellerEmailSnapshot.present
            ? sellerEmailSnapshot.value
            : this.sellerEmailSnapshot,
        sellerAddressSnapshot: sellerAddressSnapshot.present
            ? sellerAddressSnapshot.value
            : this.sellerAddressSnapshot,
        customerNameSnapshot: customerNameSnapshot ?? this.customerNameSnapshot,
        customerPhoneSnapshot: customerPhoneSnapshot.present
            ? customerPhoneSnapshot.value
            : this.customerPhoneSnapshot,
        customerEmailSnapshot: customerEmailSnapshot.present
            ? customerEmailSnapshot.value
            : this.customerEmailSnapshot,
        customerAddressSnapshot: customerAddressSnapshot.present
            ? customerAddressSnapshot.value
            : this.customerAddressSnapshot,
        termsSnapshot:
            termsSnapshot.present ? termsSnapshot.value : this.termsSnapshot,
        subtotalPaise: subtotalPaise ?? this.subtotalPaise,
        itemDiscountTotalPaise:
            itemDiscountTotalPaise ?? this.itemDiscountTotalPaise,
        invoiceDiscountType: invoiceDiscountType ?? this.invoiceDiscountType,
        invoiceDiscountInputPaise: invoiceDiscountInputPaise.present
            ? invoiceDiscountInputPaise.value
            : this.invoiceDiscountInputPaise,
        invoiceDiscountRateBps: invoiceDiscountRateBps.present
            ? invoiceDiscountRateBps.value
            : this.invoiceDiscountRateBps,
        invoiceDiscountPaise: invoiceDiscountPaise ?? this.invoiceDiscountPaise,
        chargesTotalPaise: chargesTotalPaise ?? this.chargesTotalPaise,
        taxTotalPaise: taxTotalPaise ?? this.taxTotalPaise,
        roundingAdjustmentPaise:
            roundingAdjustmentPaise ?? this.roundingAdjustmentPaise,
        grandTotalPaise: grandTotalPaise ?? this.grandTotalPaise,
        taxMode: taxMode ?? this.taxMode,
        placeOfSupplyCode: placeOfSupplyCode.present
            ? placeOfSupplyCode.value
            : this.placeOfSupplyCode,
        cancelledAt: cancelledAt.present ? cancelledAt.value : this.cancelledAt,
        cancellationReason: cancellationReason.present
            ? cancellationReason.value
            : this.cancellationReason,
        issuedAt: issuedAt.present ? issuedAt.value : this.issuedAt,
        sellerGstinSnapshot: sellerGstinSnapshot.present
            ? sellerGstinSnapshot.value
            : this.sellerGstinSnapshot,
        customerGstinSnapshot: customerGstinSnapshot.present
            ? customerGstinSnapshot.value
            : this.customerGstinSnapshot,
        signatureImageSnapshot: signatureImageSnapshot.present
            ? signatureImageSnapshot.value
            : this.signatureImageSnapshot,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  InvoiceRow copyWithCompanion(InvoicesTableCompanion data) {
    return InvoiceRow(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      customerId:
          data.customerId.present ? data.customerId.value : this.customerId,
      correctsInvoiceId: data.correctsInvoiceId.present
          ? data.correctsInvoiceId.value
          : this.correctsInvoiceId,
      invoiceNumber: data.invoiceNumber.present
          ? data.invoiceNumber.value
          : this.invoiceNumber,
      sequenceNumber: data.sequenceNumber.present
          ? data.sequenceNumber.value
          : this.sequenceNumber,
      status: data.status.present ? data.status.value : this.status,
      invoiceDate:
          data.invoiceDate.present ? data.invoiceDate.value : this.invoiceDate,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      sellerNameSnapshot: data.sellerNameSnapshot.present
          ? data.sellerNameSnapshot.value
          : this.sellerNameSnapshot,
      sellerPhoneSnapshot: data.sellerPhoneSnapshot.present
          ? data.sellerPhoneSnapshot.value
          : this.sellerPhoneSnapshot,
      sellerEmailSnapshot: data.sellerEmailSnapshot.present
          ? data.sellerEmailSnapshot.value
          : this.sellerEmailSnapshot,
      sellerAddressSnapshot: data.sellerAddressSnapshot.present
          ? data.sellerAddressSnapshot.value
          : this.sellerAddressSnapshot,
      customerNameSnapshot: data.customerNameSnapshot.present
          ? data.customerNameSnapshot.value
          : this.customerNameSnapshot,
      customerPhoneSnapshot: data.customerPhoneSnapshot.present
          ? data.customerPhoneSnapshot.value
          : this.customerPhoneSnapshot,
      customerEmailSnapshot: data.customerEmailSnapshot.present
          ? data.customerEmailSnapshot.value
          : this.customerEmailSnapshot,
      customerAddressSnapshot: data.customerAddressSnapshot.present
          ? data.customerAddressSnapshot.value
          : this.customerAddressSnapshot,
      termsSnapshot: data.termsSnapshot.present
          ? data.termsSnapshot.value
          : this.termsSnapshot,
      subtotalPaise: data.subtotalPaise.present
          ? data.subtotalPaise.value
          : this.subtotalPaise,
      itemDiscountTotalPaise: data.itemDiscountTotalPaise.present
          ? data.itemDiscountTotalPaise.value
          : this.itemDiscountTotalPaise,
      invoiceDiscountType: data.invoiceDiscountType.present
          ? data.invoiceDiscountType.value
          : this.invoiceDiscountType,
      invoiceDiscountInputPaise: data.invoiceDiscountInputPaise.present
          ? data.invoiceDiscountInputPaise.value
          : this.invoiceDiscountInputPaise,
      invoiceDiscountRateBps: data.invoiceDiscountRateBps.present
          ? data.invoiceDiscountRateBps.value
          : this.invoiceDiscountRateBps,
      invoiceDiscountPaise: data.invoiceDiscountPaise.present
          ? data.invoiceDiscountPaise.value
          : this.invoiceDiscountPaise,
      chargesTotalPaise: data.chargesTotalPaise.present
          ? data.chargesTotalPaise.value
          : this.chargesTotalPaise,
      taxTotalPaise: data.taxTotalPaise.present
          ? data.taxTotalPaise.value
          : this.taxTotalPaise,
      roundingAdjustmentPaise: data.roundingAdjustmentPaise.present
          ? data.roundingAdjustmentPaise.value
          : this.roundingAdjustmentPaise,
      grandTotalPaise: data.grandTotalPaise.present
          ? data.grandTotalPaise.value
          : this.grandTotalPaise,
      taxMode: data.taxMode.present ? data.taxMode.value : this.taxMode,
      placeOfSupplyCode: data.placeOfSupplyCode.present
          ? data.placeOfSupplyCode.value
          : this.placeOfSupplyCode,
      cancelledAt:
          data.cancelledAt.present ? data.cancelledAt.value : this.cancelledAt,
      cancellationReason: data.cancellationReason.present
          ? data.cancellationReason.value
          : this.cancellationReason,
      issuedAt: data.issuedAt.present ? data.issuedAt.value : this.issuedAt,
      sellerGstinSnapshot: data.sellerGstinSnapshot.present
          ? data.sellerGstinSnapshot.value
          : this.sellerGstinSnapshot,
      customerGstinSnapshot: data.customerGstinSnapshot.present
          ? data.customerGstinSnapshot.value
          : this.customerGstinSnapshot,
      signatureImageSnapshot: data.signatureImageSnapshot.present
          ? data.signatureImageSnapshot.value
          : this.signatureImageSnapshot,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('customerId: $customerId, ')
          ..write('correctsInvoiceId: $correctsInvoiceId, ')
          ..write('invoiceNumber: $invoiceNumber, ')
          ..write('sequenceNumber: $sequenceNumber, ')
          ..write('status: $status, ')
          ..write('invoiceDate: $invoiceDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('sellerNameSnapshot: $sellerNameSnapshot, ')
          ..write('sellerPhoneSnapshot: $sellerPhoneSnapshot, ')
          ..write('sellerEmailSnapshot: $sellerEmailSnapshot, ')
          ..write('sellerAddressSnapshot: $sellerAddressSnapshot, ')
          ..write('customerNameSnapshot: $customerNameSnapshot, ')
          ..write('customerPhoneSnapshot: $customerPhoneSnapshot, ')
          ..write('customerEmailSnapshot: $customerEmailSnapshot, ')
          ..write('customerAddressSnapshot: $customerAddressSnapshot, ')
          ..write('termsSnapshot: $termsSnapshot, ')
          ..write('subtotalPaise: $subtotalPaise, ')
          ..write('itemDiscountTotalPaise: $itemDiscountTotalPaise, ')
          ..write('invoiceDiscountType: $invoiceDiscountType, ')
          ..write('invoiceDiscountInputPaise: $invoiceDiscountInputPaise, ')
          ..write('invoiceDiscountRateBps: $invoiceDiscountRateBps, ')
          ..write('invoiceDiscountPaise: $invoiceDiscountPaise, ')
          ..write('chargesTotalPaise: $chargesTotalPaise, ')
          ..write('taxTotalPaise: $taxTotalPaise, ')
          ..write('roundingAdjustmentPaise: $roundingAdjustmentPaise, ')
          ..write('grandTotalPaise: $grandTotalPaise, ')
          ..write('taxMode: $taxMode, ')
          ..write('placeOfSupplyCode: $placeOfSupplyCode, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('cancellationReason: $cancellationReason, ')
          ..write('issuedAt: $issuedAt, ')
          ..write('sellerGstinSnapshot: $sellerGstinSnapshot, ')
          ..write('customerGstinSnapshot: $customerGstinSnapshot, ')
          ..write('signatureImageSnapshot: $signatureImageSnapshot, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        businessId,
        customerId,
        correctsInvoiceId,
        invoiceNumber,
        sequenceNumber,
        status,
        invoiceDate,
        dueDate,
        currencyCode,
        sellerNameSnapshot,
        sellerPhoneSnapshot,
        sellerEmailSnapshot,
        sellerAddressSnapshot,
        customerNameSnapshot,
        customerPhoneSnapshot,
        customerEmailSnapshot,
        customerAddressSnapshot,
        termsSnapshot,
        subtotalPaise,
        itemDiscountTotalPaise,
        invoiceDiscountType,
        invoiceDiscountInputPaise,
        invoiceDiscountRateBps,
        invoiceDiscountPaise,
        chargesTotalPaise,
        taxTotalPaise,
        roundingAdjustmentPaise,
        grandTotalPaise,
        taxMode,
        placeOfSupplyCode,
        cancelledAt,
        cancellationReason,
        issuedAt,
        sellerGstinSnapshot,
        customerGstinSnapshot,
        signatureImageSnapshot,
        createdAt,
        updatedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvoiceRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.customerId == this.customerId &&
          other.correctsInvoiceId == this.correctsInvoiceId &&
          other.invoiceNumber == this.invoiceNumber &&
          other.sequenceNumber == this.sequenceNumber &&
          other.status == this.status &&
          other.invoiceDate == this.invoiceDate &&
          other.dueDate == this.dueDate &&
          other.currencyCode == this.currencyCode &&
          other.sellerNameSnapshot == this.sellerNameSnapshot &&
          other.sellerPhoneSnapshot == this.sellerPhoneSnapshot &&
          other.sellerEmailSnapshot == this.sellerEmailSnapshot &&
          other.sellerAddressSnapshot == this.sellerAddressSnapshot &&
          other.customerNameSnapshot == this.customerNameSnapshot &&
          other.customerPhoneSnapshot == this.customerPhoneSnapshot &&
          other.customerEmailSnapshot == this.customerEmailSnapshot &&
          other.customerAddressSnapshot == this.customerAddressSnapshot &&
          other.termsSnapshot == this.termsSnapshot &&
          other.subtotalPaise == this.subtotalPaise &&
          other.itemDiscountTotalPaise == this.itemDiscountTotalPaise &&
          other.invoiceDiscountType == this.invoiceDiscountType &&
          other.invoiceDiscountInputPaise == this.invoiceDiscountInputPaise &&
          other.invoiceDiscountRateBps == this.invoiceDiscountRateBps &&
          other.invoiceDiscountPaise == this.invoiceDiscountPaise &&
          other.chargesTotalPaise == this.chargesTotalPaise &&
          other.taxTotalPaise == this.taxTotalPaise &&
          other.roundingAdjustmentPaise == this.roundingAdjustmentPaise &&
          other.grandTotalPaise == this.grandTotalPaise &&
          other.taxMode == this.taxMode &&
          other.placeOfSupplyCode == this.placeOfSupplyCode &&
          other.cancelledAt == this.cancelledAt &&
          other.cancellationReason == this.cancellationReason &&
          other.issuedAt == this.issuedAt &&
          other.sellerGstinSnapshot == this.sellerGstinSnapshot &&
          other.customerGstinSnapshot == this.customerGstinSnapshot &&
          other.signatureImageSnapshot == this.signatureImageSnapshot &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class InvoicesTableCompanion extends UpdateCompanion<InvoiceRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String?> customerId;
  final Value<String?> correctsInvoiceId;
  final Value<String?> invoiceNumber;
  final Value<int?> sequenceNumber;
  final Value<String> status;
  final Value<String> invoiceDate;
  final Value<String?> dueDate;
  final Value<String> currencyCode;
  final Value<String> sellerNameSnapshot;
  final Value<String?> sellerPhoneSnapshot;
  final Value<String?> sellerEmailSnapshot;
  final Value<String?> sellerAddressSnapshot;
  final Value<String> customerNameSnapshot;
  final Value<String?> customerPhoneSnapshot;
  final Value<String?> customerEmailSnapshot;
  final Value<String?> customerAddressSnapshot;
  final Value<String?> termsSnapshot;
  final Value<int> subtotalPaise;
  final Value<int> itemDiscountTotalPaise;
  final Value<String> invoiceDiscountType;
  final Value<int?> invoiceDiscountInputPaise;
  final Value<int?> invoiceDiscountRateBps;
  final Value<int> invoiceDiscountPaise;
  final Value<int> chargesTotalPaise;
  final Value<int> taxTotalPaise;
  final Value<int> roundingAdjustmentPaise;
  final Value<int> grandTotalPaise;
  final Value<String> taxMode;
  final Value<String?> placeOfSupplyCode;
  final Value<int?> cancelledAt;
  final Value<String?> cancellationReason;
  final Value<int?> issuedAt;
  final Value<String?> sellerGstinSnapshot;
  final Value<String?> customerGstinSnapshot;
  final Value<String?> signatureImageSnapshot;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const InvoicesTableCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.correctsInvoiceId = const Value.absent(),
    this.invoiceNumber = const Value.absent(),
    this.sequenceNumber = const Value.absent(),
    this.status = const Value.absent(),
    this.invoiceDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.sellerNameSnapshot = const Value.absent(),
    this.sellerPhoneSnapshot = const Value.absent(),
    this.sellerEmailSnapshot = const Value.absent(),
    this.sellerAddressSnapshot = const Value.absent(),
    this.customerNameSnapshot = const Value.absent(),
    this.customerPhoneSnapshot = const Value.absent(),
    this.customerEmailSnapshot = const Value.absent(),
    this.customerAddressSnapshot = const Value.absent(),
    this.termsSnapshot = const Value.absent(),
    this.subtotalPaise = const Value.absent(),
    this.itemDiscountTotalPaise = const Value.absent(),
    this.invoiceDiscountType = const Value.absent(),
    this.invoiceDiscountInputPaise = const Value.absent(),
    this.invoiceDiscountRateBps = const Value.absent(),
    this.invoiceDiscountPaise = const Value.absent(),
    this.chargesTotalPaise = const Value.absent(),
    this.taxTotalPaise = const Value.absent(),
    this.roundingAdjustmentPaise = const Value.absent(),
    this.grandTotalPaise = const Value.absent(),
    this.taxMode = const Value.absent(),
    this.placeOfSupplyCode = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.cancellationReason = const Value.absent(),
    this.issuedAt = const Value.absent(),
    this.sellerGstinSnapshot = const Value.absent(),
    this.customerGstinSnapshot = const Value.absent(),
    this.signatureImageSnapshot = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvoicesTableCompanion.insert({
    required String id,
    required String businessId,
    this.customerId = const Value.absent(),
    this.correctsInvoiceId = const Value.absent(),
    this.invoiceNumber = const Value.absent(),
    this.sequenceNumber = const Value.absent(),
    this.status = const Value.absent(),
    required String invoiceDate,
    this.dueDate = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.sellerNameSnapshot = const Value.absent(),
    this.sellerPhoneSnapshot = const Value.absent(),
    this.sellerEmailSnapshot = const Value.absent(),
    this.sellerAddressSnapshot = const Value.absent(),
    required String customerNameSnapshot,
    this.customerPhoneSnapshot = const Value.absent(),
    this.customerEmailSnapshot = const Value.absent(),
    this.customerAddressSnapshot = const Value.absent(),
    this.termsSnapshot = const Value.absent(),
    this.subtotalPaise = const Value.absent(),
    this.itemDiscountTotalPaise = const Value.absent(),
    this.invoiceDiscountType = const Value.absent(),
    this.invoiceDiscountInputPaise = const Value.absent(),
    this.invoiceDiscountRateBps = const Value.absent(),
    this.invoiceDiscountPaise = const Value.absent(),
    this.chargesTotalPaise = const Value.absent(),
    this.taxTotalPaise = const Value.absent(),
    this.roundingAdjustmentPaise = const Value.absent(),
    this.grandTotalPaise = const Value.absent(),
    this.taxMode = const Value.absent(),
    this.placeOfSupplyCode = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.cancellationReason = const Value.absent(),
    this.issuedAt = const Value.absent(),
    this.sellerGstinSnapshot = const Value.absent(),
    this.customerGstinSnapshot = const Value.absent(),
    this.signatureImageSnapshot = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        invoiceDate = Value(invoiceDate),
        customerNameSnapshot = Value(customerNameSnapshot),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<InvoiceRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? customerId,
    Expression<String>? correctsInvoiceId,
    Expression<String>? invoiceNumber,
    Expression<int>? sequenceNumber,
    Expression<String>? status,
    Expression<String>? invoiceDate,
    Expression<String>? dueDate,
    Expression<String>? currencyCode,
    Expression<String>? sellerNameSnapshot,
    Expression<String>? sellerPhoneSnapshot,
    Expression<String>? sellerEmailSnapshot,
    Expression<String>? sellerAddressSnapshot,
    Expression<String>? customerNameSnapshot,
    Expression<String>? customerPhoneSnapshot,
    Expression<String>? customerEmailSnapshot,
    Expression<String>? customerAddressSnapshot,
    Expression<String>? termsSnapshot,
    Expression<int>? subtotalPaise,
    Expression<int>? itemDiscountTotalPaise,
    Expression<String>? invoiceDiscountType,
    Expression<int>? invoiceDiscountInputPaise,
    Expression<int>? invoiceDiscountRateBps,
    Expression<int>? invoiceDiscountPaise,
    Expression<int>? chargesTotalPaise,
    Expression<int>? taxTotalPaise,
    Expression<int>? roundingAdjustmentPaise,
    Expression<int>? grandTotalPaise,
    Expression<String>? taxMode,
    Expression<String>? placeOfSupplyCode,
    Expression<int>? cancelledAt,
    Expression<String>? cancellationReason,
    Expression<int>? issuedAt,
    Expression<String>? sellerGstinSnapshot,
    Expression<String>? customerGstinSnapshot,
    Expression<String>? signatureImageSnapshot,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (customerId != null) 'customer_id': customerId,
      if (correctsInvoiceId != null) 'corrects_invoice_id': correctsInvoiceId,
      if (invoiceNumber != null) 'invoice_number': invoiceNumber,
      if (sequenceNumber != null) 'sequence_number': sequenceNumber,
      if (status != null) 'status': status,
      if (invoiceDate != null) 'invoice_date': invoiceDate,
      if (dueDate != null) 'due_date': dueDate,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (sellerNameSnapshot != null)
        'seller_name_snapshot': sellerNameSnapshot,
      if (sellerPhoneSnapshot != null)
        'seller_phone_snapshot': sellerPhoneSnapshot,
      if (sellerEmailSnapshot != null)
        'seller_email_snapshot': sellerEmailSnapshot,
      if (sellerAddressSnapshot != null)
        'seller_address_snapshot': sellerAddressSnapshot,
      if (customerNameSnapshot != null)
        'customer_name_snapshot': customerNameSnapshot,
      if (customerPhoneSnapshot != null)
        'customer_phone_snapshot': customerPhoneSnapshot,
      if (customerEmailSnapshot != null)
        'customer_email_snapshot': customerEmailSnapshot,
      if (customerAddressSnapshot != null)
        'customer_address_snapshot': customerAddressSnapshot,
      if (termsSnapshot != null) 'terms_snapshot': termsSnapshot,
      if (subtotalPaise != null) 'subtotal_paise': subtotalPaise,
      if (itemDiscountTotalPaise != null)
        'item_discount_total_paise': itemDiscountTotalPaise,
      if (invoiceDiscountType != null)
        'invoice_discount_type': invoiceDiscountType,
      if (invoiceDiscountInputPaise != null)
        'invoice_discount_input_paise': invoiceDiscountInputPaise,
      if (invoiceDiscountRateBps != null)
        'invoice_discount_rate_bps': invoiceDiscountRateBps,
      if (invoiceDiscountPaise != null)
        'invoice_discount_paise': invoiceDiscountPaise,
      if (chargesTotalPaise != null) 'charges_total_paise': chargesTotalPaise,
      if (taxTotalPaise != null) 'tax_total_paise': taxTotalPaise,
      if (roundingAdjustmentPaise != null)
        'rounding_adjustment_paise': roundingAdjustmentPaise,
      if (grandTotalPaise != null) 'grand_total_paise': grandTotalPaise,
      if (taxMode != null) 'tax_mode': taxMode,
      if (placeOfSupplyCode != null) 'place_of_supply_code': placeOfSupplyCode,
      if (cancelledAt != null) 'cancelled_at': cancelledAt,
      if (cancellationReason != null) 'cancellation_reason': cancellationReason,
      if (issuedAt != null) 'issued_at': issuedAt,
      if (sellerGstinSnapshot != null)
        'seller_gstin_snapshot': sellerGstinSnapshot,
      if (customerGstinSnapshot != null)
        'customer_gstin_snapshot': customerGstinSnapshot,
      if (signatureImageSnapshot != null)
        'signature_image_snapshot': signatureImageSnapshot,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvoicesTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String?>? customerId,
      Value<String?>? correctsInvoiceId,
      Value<String?>? invoiceNumber,
      Value<int?>? sequenceNumber,
      Value<String>? status,
      Value<String>? invoiceDate,
      Value<String?>? dueDate,
      Value<String>? currencyCode,
      Value<String>? sellerNameSnapshot,
      Value<String?>? sellerPhoneSnapshot,
      Value<String?>? sellerEmailSnapshot,
      Value<String?>? sellerAddressSnapshot,
      Value<String>? customerNameSnapshot,
      Value<String?>? customerPhoneSnapshot,
      Value<String?>? customerEmailSnapshot,
      Value<String?>? customerAddressSnapshot,
      Value<String?>? termsSnapshot,
      Value<int>? subtotalPaise,
      Value<int>? itemDiscountTotalPaise,
      Value<String>? invoiceDiscountType,
      Value<int?>? invoiceDiscountInputPaise,
      Value<int?>? invoiceDiscountRateBps,
      Value<int>? invoiceDiscountPaise,
      Value<int>? chargesTotalPaise,
      Value<int>? taxTotalPaise,
      Value<int>? roundingAdjustmentPaise,
      Value<int>? grandTotalPaise,
      Value<String>? taxMode,
      Value<String?>? placeOfSupplyCode,
      Value<int?>? cancelledAt,
      Value<String?>? cancellationReason,
      Value<int?>? issuedAt,
      Value<String?>? sellerGstinSnapshot,
      Value<String?>? customerGstinSnapshot,
      Value<String?>? signatureImageSnapshot,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int>? rowid}) {
    return InvoicesTableCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      customerId: customerId ?? this.customerId,
      correctsInvoiceId: correctsInvoiceId ?? this.correctsInvoiceId,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      sequenceNumber: sequenceNumber ?? this.sequenceNumber,
      status: status ?? this.status,
      invoiceDate: invoiceDate ?? this.invoiceDate,
      dueDate: dueDate ?? this.dueDate,
      currencyCode: currencyCode ?? this.currencyCode,
      sellerNameSnapshot: sellerNameSnapshot ?? this.sellerNameSnapshot,
      sellerPhoneSnapshot: sellerPhoneSnapshot ?? this.sellerPhoneSnapshot,
      sellerEmailSnapshot: sellerEmailSnapshot ?? this.sellerEmailSnapshot,
      sellerAddressSnapshot:
          sellerAddressSnapshot ?? this.sellerAddressSnapshot,
      customerNameSnapshot: customerNameSnapshot ?? this.customerNameSnapshot,
      customerPhoneSnapshot:
          customerPhoneSnapshot ?? this.customerPhoneSnapshot,
      customerEmailSnapshot:
          customerEmailSnapshot ?? this.customerEmailSnapshot,
      customerAddressSnapshot:
          customerAddressSnapshot ?? this.customerAddressSnapshot,
      termsSnapshot: termsSnapshot ?? this.termsSnapshot,
      subtotalPaise: subtotalPaise ?? this.subtotalPaise,
      itemDiscountTotalPaise:
          itemDiscountTotalPaise ?? this.itemDiscountTotalPaise,
      invoiceDiscountType: invoiceDiscountType ?? this.invoiceDiscountType,
      invoiceDiscountInputPaise:
          invoiceDiscountInputPaise ?? this.invoiceDiscountInputPaise,
      invoiceDiscountRateBps:
          invoiceDiscountRateBps ?? this.invoiceDiscountRateBps,
      invoiceDiscountPaise: invoiceDiscountPaise ?? this.invoiceDiscountPaise,
      chargesTotalPaise: chargesTotalPaise ?? this.chargesTotalPaise,
      taxTotalPaise: taxTotalPaise ?? this.taxTotalPaise,
      roundingAdjustmentPaise:
          roundingAdjustmentPaise ?? this.roundingAdjustmentPaise,
      grandTotalPaise: grandTotalPaise ?? this.grandTotalPaise,
      taxMode: taxMode ?? this.taxMode,
      placeOfSupplyCode: placeOfSupplyCode ?? this.placeOfSupplyCode,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      issuedAt: issuedAt ?? this.issuedAt,
      sellerGstinSnapshot: sellerGstinSnapshot ?? this.sellerGstinSnapshot,
      customerGstinSnapshot:
          customerGstinSnapshot ?? this.customerGstinSnapshot,
      signatureImageSnapshot:
          signatureImageSnapshot ?? this.signatureImageSnapshot,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (correctsInvoiceId.present) {
      map['corrects_invoice_id'] = Variable<String>(correctsInvoiceId.value);
    }
    if (invoiceNumber.present) {
      map['invoice_number'] = Variable<String>(invoiceNumber.value);
    }
    if (sequenceNumber.present) {
      map['sequence_number'] = Variable<int>(sequenceNumber.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (invoiceDate.present) {
      map['invoice_date'] = Variable<String>(invoiceDate.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (sellerNameSnapshot.present) {
      map['seller_name_snapshot'] = Variable<String>(sellerNameSnapshot.value);
    }
    if (sellerPhoneSnapshot.present) {
      map['seller_phone_snapshot'] =
          Variable<String>(sellerPhoneSnapshot.value);
    }
    if (sellerEmailSnapshot.present) {
      map['seller_email_snapshot'] =
          Variable<String>(sellerEmailSnapshot.value);
    }
    if (sellerAddressSnapshot.present) {
      map['seller_address_snapshot'] =
          Variable<String>(sellerAddressSnapshot.value);
    }
    if (customerNameSnapshot.present) {
      map['customer_name_snapshot'] =
          Variable<String>(customerNameSnapshot.value);
    }
    if (customerPhoneSnapshot.present) {
      map['customer_phone_snapshot'] =
          Variable<String>(customerPhoneSnapshot.value);
    }
    if (customerEmailSnapshot.present) {
      map['customer_email_snapshot'] =
          Variable<String>(customerEmailSnapshot.value);
    }
    if (customerAddressSnapshot.present) {
      map['customer_address_snapshot'] =
          Variable<String>(customerAddressSnapshot.value);
    }
    if (termsSnapshot.present) {
      map['terms_snapshot'] = Variable<String>(termsSnapshot.value);
    }
    if (subtotalPaise.present) {
      map['subtotal_paise'] = Variable<int>(subtotalPaise.value);
    }
    if (itemDiscountTotalPaise.present) {
      map['item_discount_total_paise'] =
          Variable<int>(itemDiscountTotalPaise.value);
    }
    if (invoiceDiscountType.present) {
      map['invoice_discount_type'] =
          Variable<String>(invoiceDiscountType.value);
    }
    if (invoiceDiscountInputPaise.present) {
      map['invoice_discount_input_paise'] =
          Variable<int>(invoiceDiscountInputPaise.value);
    }
    if (invoiceDiscountRateBps.present) {
      map['invoice_discount_rate_bps'] =
          Variable<int>(invoiceDiscountRateBps.value);
    }
    if (invoiceDiscountPaise.present) {
      map['invoice_discount_paise'] = Variable<int>(invoiceDiscountPaise.value);
    }
    if (chargesTotalPaise.present) {
      map['charges_total_paise'] = Variable<int>(chargesTotalPaise.value);
    }
    if (taxTotalPaise.present) {
      map['tax_total_paise'] = Variable<int>(taxTotalPaise.value);
    }
    if (roundingAdjustmentPaise.present) {
      map['rounding_adjustment_paise'] =
          Variable<int>(roundingAdjustmentPaise.value);
    }
    if (grandTotalPaise.present) {
      map['grand_total_paise'] = Variable<int>(grandTotalPaise.value);
    }
    if (taxMode.present) {
      map['tax_mode'] = Variable<String>(taxMode.value);
    }
    if (placeOfSupplyCode.present) {
      map['place_of_supply_code'] = Variable<String>(placeOfSupplyCode.value);
    }
    if (cancelledAt.present) {
      map['cancelled_at'] = Variable<int>(cancelledAt.value);
    }
    if (cancellationReason.present) {
      map['cancellation_reason'] = Variable<String>(cancellationReason.value);
    }
    if (issuedAt.present) {
      map['issued_at'] = Variable<int>(issuedAt.value);
    }
    if (sellerGstinSnapshot.present) {
      map['seller_gstin_snapshot'] =
          Variable<String>(sellerGstinSnapshot.value);
    }
    if (customerGstinSnapshot.present) {
      map['customer_gstin_snapshot'] =
          Variable<String>(customerGstinSnapshot.value);
    }
    if (signatureImageSnapshot.present) {
      map['signature_image_snapshot'] =
          Variable<String>(signatureImageSnapshot.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvoicesTableCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('customerId: $customerId, ')
          ..write('correctsInvoiceId: $correctsInvoiceId, ')
          ..write('invoiceNumber: $invoiceNumber, ')
          ..write('sequenceNumber: $sequenceNumber, ')
          ..write('status: $status, ')
          ..write('invoiceDate: $invoiceDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('sellerNameSnapshot: $sellerNameSnapshot, ')
          ..write('sellerPhoneSnapshot: $sellerPhoneSnapshot, ')
          ..write('sellerEmailSnapshot: $sellerEmailSnapshot, ')
          ..write('sellerAddressSnapshot: $sellerAddressSnapshot, ')
          ..write('customerNameSnapshot: $customerNameSnapshot, ')
          ..write('customerPhoneSnapshot: $customerPhoneSnapshot, ')
          ..write('customerEmailSnapshot: $customerEmailSnapshot, ')
          ..write('customerAddressSnapshot: $customerAddressSnapshot, ')
          ..write('termsSnapshot: $termsSnapshot, ')
          ..write('subtotalPaise: $subtotalPaise, ')
          ..write('itemDiscountTotalPaise: $itemDiscountTotalPaise, ')
          ..write('invoiceDiscountType: $invoiceDiscountType, ')
          ..write('invoiceDiscountInputPaise: $invoiceDiscountInputPaise, ')
          ..write('invoiceDiscountRateBps: $invoiceDiscountRateBps, ')
          ..write('invoiceDiscountPaise: $invoiceDiscountPaise, ')
          ..write('chargesTotalPaise: $chargesTotalPaise, ')
          ..write('taxTotalPaise: $taxTotalPaise, ')
          ..write('roundingAdjustmentPaise: $roundingAdjustmentPaise, ')
          ..write('grandTotalPaise: $grandTotalPaise, ')
          ..write('taxMode: $taxMode, ')
          ..write('placeOfSupplyCode: $placeOfSupplyCode, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('cancellationReason: $cancellationReason, ')
          ..write('issuedAt: $issuedAt, ')
          ..write('sellerGstinSnapshot: $sellerGstinSnapshot, ')
          ..write('customerGstinSnapshot: $customerGstinSnapshot, ')
          ..write('signatureImageSnapshot: $signatureImageSnapshot, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvoiceItemsTableTable extends InvoiceItemsTable
    with TableInfo<$InvoiceItemsTableTable, InvoiceItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoiceItemsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _invoiceIdMeta =
      const VerificationMeta('invoiceId');
  @override
  late final GeneratedColumn<String> invoiceId = GeneratedColumn<String>(
      'invoice_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL REFERENCES invoices(id) ON DELETE CASCADE');
  static const VerificationMeta _productServiceIdMeta =
      const VerificationMeta('productServiceId');
  @override
  late final GeneratedColumn<String> productServiceId = GeneratedColumn<String>(
      'product_service_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints:
          'NULL REFERENCES products_services(id) ON DELETE SET NULL');
  static const VerificationMeta _lineOrderMeta =
      const VerificationMeta('lineOrder');
  @override
  late final GeneratedColumn<int> lineOrder = GeneratedColumn<int>(
      'line_order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _nameSnapshotMeta =
      const VerificationMeta('nameSnapshot');
  @override
  late final GeneratedColumn<String> nameSnapshot = GeneratedColumn<String>(
      'name_snapshot', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionSnapshotMeta =
      const VerificationMeta('descriptionSnapshot');
  @override
  late final GeneratedColumn<String> descriptionSnapshot =
      GeneratedColumn<String>('description_snapshot', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _unitLabelSnapshotMeta =
      const VerificationMeta('unitLabelSnapshot');
  @override
  late final GeneratedColumn<String> unitLabelSnapshot =
      GeneratedColumn<String>('unit_label_snapshot', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('service'));
  static const VerificationMeta _quantityMilliMeta =
      const VerificationMeta('quantityMilli');
  @override
  late final GeneratedColumn<int> quantityMilli = GeneratedColumn<int>(
      'quantity_milli', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _unitPricePaiseMeta =
      const VerificationMeta('unitPricePaise');
  @override
  late final GeneratedColumn<int> unitPricePaise = GeneratedColumn<int>(
      'unit_price_paise', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _grossAmountPaiseMeta =
      const VerificationMeta('grossAmountPaise');
  @override
  late final GeneratedColumn<int> grossAmountPaise = GeneratedColumn<int>(
      'gross_amount_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _discountTypeMeta =
      const VerificationMeta('discountType');
  @override
  late final GeneratedColumn<String> discountType = GeneratedColumn<String>(
      'discount_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('none'));
  static const VerificationMeta _discountInputPaiseMeta =
      const VerificationMeta('discountInputPaise');
  @override
  late final GeneratedColumn<int> discountInputPaise = GeneratedColumn<int>(
      'discount_input_paise', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _discountRateBpsMeta =
      const VerificationMeta('discountRateBps');
  @override
  late final GeneratedColumn<int> discountRateBps = GeneratedColumn<int>(
      'discount_rate_bps', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _discountPaiseMeta =
      const VerificationMeta('discountPaise');
  @override
  late final GeneratedColumn<int> discountPaise = GeneratedColumn<int>(
      'discount_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _netBeforeInvoiceDiscountPaiseMeta =
      const VerificationMeta('netBeforeInvoiceDiscountPaise');
  @override
  late final GeneratedColumn<int> netBeforeInvoiceDiscountPaise =
      GeneratedColumn<int>(
          'net_before_invoice_discount_paise', aliasedName, false,
          type: DriftSqlType.int,
          requiredDuringInsert: false,
          defaultValue: const Constant(0));
  static const VerificationMeta _invoiceDiscountSharePaiseMeta =
      const VerificationMeta('invoiceDiscountSharePaise');
  @override
  late final GeneratedColumn<int> invoiceDiscountSharePaise =
      GeneratedColumn<int>('invoice_discount_share_paise', aliasedName, false,
          type: DriftSqlType.int,
          requiredDuringInsert: false,
          defaultValue: const Constant(0));
  static const VerificationMeta _taxableAmountPaiseMeta =
      const VerificationMeta('taxableAmountPaise');
  @override
  late final GeneratedColumn<int> taxableAmountPaise = GeneratedColumn<int>(
      'taxable_amount_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _hsnSacMeta = const VerificationMeta('hsnSac');
  @override
  late final GeneratedColumn<String> hsnSac = GeneratedColumn<String>(
      'hsn_sac', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _gstRateBpsMeta =
      const VerificationMeta('gstRateBps');
  @override
  late final GeneratedColumn<int> gstRateBps = GeneratedColumn<int>(
      'gst_rate_bps', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _taxAmountPaiseMeta =
      const VerificationMeta('taxAmountPaise');
  @override
  late final GeneratedColumn<int> taxAmountPaise = GeneratedColumn<int>(
      'tax_amount_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lineTotalPaiseMeta =
      const VerificationMeta('lineTotalPaise');
  @override
  late final GeneratedColumn<int> lineTotalPaise = GeneratedColumn<int>(
      'line_total_paise', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        invoiceId,
        productServiceId,
        lineOrder,
        nameSnapshot,
        descriptionSnapshot,
        unitLabelSnapshot,
        quantityMilli,
        unitPricePaise,
        grossAmountPaise,
        discountType,
        discountInputPaise,
        discountRateBps,
        discountPaise,
        netBeforeInvoiceDiscountPaise,
        invoiceDiscountSharePaise,
        taxableAmountPaise,
        hsnSac,
        gstRateBps,
        taxAmountPaise,
        lineTotalPaise,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoice_items';
  @override
  VerificationContext validateIntegrity(Insertable<InvoiceItemRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('invoice_id')) {
      context.handle(_invoiceIdMeta,
          invoiceId.isAcceptableOrUnknown(data['invoice_id']!, _invoiceIdMeta));
    } else if (isInserting) {
      context.missing(_invoiceIdMeta);
    }
    if (data.containsKey('product_service_id')) {
      context.handle(
          _productServiceIdMeta,
          productServiceId.isAcceptableOrUnknown(
              data['product_service_id']!, _productServiceIdMeta));
    }
    if (data.containsKey('line_order')) {
      context.handle(_lineOrderMeta,
          lineOrder.isAcceptableOrUnknown(data['line_order']!, _lineOrderMeta));
    } else if (isInserting) {
      context.missing(_lineOrderMeta);
    }
    if (data.containsKey('name_snapshot')) {
      context.handle(
          _nameSnapshotMeta,
          nameSnapshot.isAcceptableOrUnknown(
              data['name_snapshot']!, _nameSnapshotMeta));
    } else if (isInserting) {
      context.missing(_nameSnapshotMeta);
    }
    if (data.containsKey('description_snapshot')) {
      context.handle(
          _descriptionSnapshotMeta,
          descriptionSnapshot.isAcceptableOrUnknown(
              data['description_snapshot']!, _descriptionSnapshotMeta));
    }
    if (data.containsKey('unit_label_snapshot')) {
      context.handle(
          _unitLabelSnapshotMeta,
          unitLabelSnapshot.isAcceptableOrUnknown(
              data['unit_label_snapshot']!, _unitLabelSnapshotMeta));
    }
    if (data.containsKey('quantity_milli')) {
      context.handle(
          _quantityMilliMeta,
          quantityMilli.isAcceptableOrUnknown(
              data['quantity_milli']!, _quantityMilliMeta));
    } else if (isInserting) {
      context.missing(_quantityMilliMeta);
    }
    if (data.containsKey('unit_price_paise')) {
      context.handle(
          _unitPricePaiseMeta,
          unitPricePaise.isAcceptableOrUnknown(
              data['unit_price_paise']!, _unitPricePaiseMeta));
    } else if (isInserting) {
      context.missing(_unitPricePaiseMeta);
    }
    if (data.containsKey('gross_amount_paise')) {
      context.handle(
          _grossAmountPaiseMeta,
          grossAmountPaise.isAcceptableOrUnknown(
              data['gross_amount_paise']!, _grossAmountPaiseMeta));
    }
    if (data.containsKey('discount_type')) {
      context.handle(
          _discountTypeMeta,
          discountType.isAcceptableOrUnknown(
              data['discount_type']!, _discountTypeMeta));
    }
    if (data.containsKey('discount_input_paise')) {
      context.handle(
          _discountInputPaiseMeta,
          discountInputPaise.isAcceptableOrUnknown(
              data['discount_input_paise']!, _discountInputPaiseMeta));
    }
    if (data.containsKey('discount_rate_bps')) {
      context.handle(
          _discountRateBpsMeta,
          discountRateBps.isAcceptableOrUnknown(
              data['discount_rate_bps']!, _discountRateBpsMeta));
    }
    if (data.containsKey('discount_paise')) {
      context.handle(
          _discountPaiseMeta,
          discountPaise.isAcceptableOrUnknown(
              data['discount_paise']!, _discountPaiseMeta));
    }
    if (data.containsKey('net_before_invoice_discount_paise')) {
      context.handle(
          _netBeforeInvoiceDiscountPaiseMeta,
          netBeforeInvoiceDiscountPaise.isAcceptableOrUnknown(
              data['net_before_invoice_discount_paise']!,
              _netBeforeInvoiceDiscountPaiseMeta));
    }
    if (data.containsKey('invoice_discount_share_paise')) {
      context.handle(
          _invoiceDiscountSharePaiseMeta,
          invoiceDiscountSharePaise.isAcceptableOrUnknown(
              data['invoice_discount_share_paise']!,
              _invoiceDiscountSharePaiseMeta));
    }
    if (data.containsKey('taxable_amount_paise')) {
      context.handle(
          _taxableAmountPaiseMeta,
          taxableAmountPaise.isAcceptableOrUnknown(
              data['taxable_amount_paise']!, _taxableAmountPaiseMeta));
    }
    if (data.containsKey('hsn_sac')) {
      context.handle(_hsnSacMeta,
          hsnSac.isAcceptableOrUnknown(data['hsn_sac']!, _hsnSacMeta));
    }
    if (data.containsKey('gst_rate_bps')) {
      context.handle(
          _gstRateBpsMeta,
          gstRateBps.isAcceptableOrUnknown(
              data['gst_rate_bps']!, _gstRateBpsMeta));
    }
    if (data.containsKey('tax_amount_paise')) {
      context.handle(
          _taxAmountPaiseMeta,
          taxAmountPaise.isAcceptableOrUnknown(
              data['tax_amount_paise']!, _taxAmountPaiseMeta));
    }
    if (data.containsKey('line_total_paise')) {
      context.handle(
          _lineTotalPaiseMeta,
          lineTotalPaise.isAcceptableOrUnknown(
              data['line_total_paise']!, _lineTotalPaiseMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InvoiceItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvoiceItemRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      invoiceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invoice_id'])!,
      productServiceId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}product_service_id']),
      lineOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}line_order'])!,
      nameSnapshot: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name_snapshot'])!,
      descriptionSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}description_snapshot']),
      unitLabelSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}unit_label_snapshot'])!,
      quantityMilli: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quantity_milli'])!,
      unitPricePaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}unit_price_paise'])!,
      grossAmountPaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}gross_amount_paise'])!,
      discountType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}discount_type'])!,
      discountInputPaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}discount_input_paise']),
      discountRateBps: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}discount_rate_bps']),
      discountPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}discount_paise'])!,
      netBeforeInvoiceDiscountPaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}net_before_invoice_discount_paise'])!,
      invoiceDiscountSharePaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}invoice_discount_share_paise'])!,
      taxableAmountPaise: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}taxable_amount_paise'])!,
      hsnSac: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hsn_sac']),
      gstRateBps: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}gst_rate_bps'])!,
      taxAmountPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}tax_amount_paise'])!,
      lineTotalPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}line_total_paise'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $InvoiceItemsTableTable createAlias(String alias) {
    return $InvoiceItemsTableTable(attachedDatabase, alias);
  }
}

class InvoiceItemRow extends DataClass implements Insertable<InvoiceItemRow> {
  final String id;
  final String invoiceId;
  final String? productServiceId;
  final int lineOrder;
  final String nameSnapshot;
  final String? descriptionSnapshot;
  final String unitLabelSnapshot;
  final int quantityMilli;
  final int unitPricePaise;
  final int grossAmountPaise;
  final String discountType;
  final int? discountInputPaise;
  final int? discountRateBps;
  final int discountPaise;
  final int netBeforeInvoiceDiscountPaise;
  final int invoiceDiscountSharePaise;
  final int taxableAmountPaise;
  final String? hsnSac;
  final int gstRateBps;
  final int taxAmountPaise;
  final int lineTotalPaise;
  final int createdAt;
  final int updatedAt;
  const InvoiceItemRow(
      {required this.id,
      required this.invoiceId,
      this.productServiceId,
      required this.lineOrder,
      required this.nameSnapshot,
      this.descriptionSnapshot,
      required this.unitLabelSnapshot,
      required this.quantityMilli,
      required this.unitPricePaise,
      required this.grossAmountPaise,
      required this.discountType,
      this.discountInputPaise,
      this.discountRateBps,
      required this.discountPaise,
      required this.netBeforeInvoiceDiscountPaise,
      required this.invoiceDiscountSharePaise,
      required this.taxableAmountPaise,
      this.hsnSac,
      required this.gstRateBps,
      required this.taxAmountPaise,
      required this.lineTotalPaise,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['invoice_id'] = Variable<String>(invoiceId);
    if (!nullToAbsent || productServiceId != null) {
      map['product_service_id'] = Variable<String>(productServiceId);
    }
    map['line_order'] = Variable<int>(lineOrder);
    map['name_snapshot'] = Variable<String>(nameSnapshot);
    if (!nullToAbsent || descriptionSnapshot != null) {
      map['description_snapshot'] = Variable<String>(descriptionSnapshot);
    }
    map['unit_label_snapshot'] = Variable<String>(unitLabelSnapshot);
    map['quantity_milli'] = Variable<int>(quantityMilli);
    map['unit_price_paise'] = Variable<int>(unitPricePaise);
    map['gross_amount_paise'] = Variable<int>(grossAmountPaise);
    map['discount_type'] = Variable<String>(discountType);
    if (!nullToAbsent || discountInputPaise != null) {
      map['discount_input_paise'] = Variable<int>(discountInputPaise);
    }
    if (!nullToAbsent || discountRateBps != null) {
      map['discount_rate_bps'] = Variable<int>(discountRateBps);
    }
    map['discount_paise'] = Variable<int>(discountPaise);
    map['net_before_invoice_discount_paise'] =
        Variable<int>(netBeforeInvoiceDiscountPaise);
    map['invoice_discount_share_paise'] =
        Variable<int>(invoiceDiscountSharePaise);
    map['taxable_amount_paise'] = Variable<int>(taxableAmountPaise);
    if (!nullToAbsent || hsnSac != null) {
      map['hsn_sac'] = Variable<String>(hsnSac);
    }
    map['gst_rate_bps'] = Variable<int>(gstRateBps);
    map['tax_amount_paise'] = Variable<int>(taxAmountPaise);
    map['line_total_paise'] = Variable<int>(lineTotalPaise);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  InvoiceItemsTableCompanion toCompanion(bool nullToAbsent) {
    return InvoiceItemsTableCompanion(
      id: Value(id),
      invoiceId: Value(invoiceId),
      productServiceId: productServiceId == null && nullToAbsent
          ? const Value.absent()
          : Value(productServiceId),
      lineOrder: Value(lineOrder),
      nameSnapshot: Value(nameSnapshot),
      descriptionSnapshot: descriptionSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(descriptionSnapshot),
      unitLabelSnapshot: Value(unitLabelSnapshot),
      quantityMilli: Value(quantityMilli),
      unitPricePaise: Value(unitPricePaise),
      grossAmountPaise: Value(grossAmountPaise),
      discountType: Value(discountType),
      discountInputPaise: discountInputPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(discountInputPaise),
      discountRateBps: discountRateBps == null && nullToAbsent
          ? const Value.absent()
          : Value(discountRateBps),
      discountPaise: Value(discountPaise),
      netBeforeInvoiceDiscountPaise: Value(netBeforeInvoiceDiscountPaise),
      invoiceDiscountSharePaise: Value(invoiceDiscountSharePaise),
      taxableAmountPaise: Value(taxableAmountPaise),
      hsnSac:
          hsnSac == null && nullToAbsent ? const Value.absent() : Value(hsnSac),
      gstRateBps: Value(gstRateBps),
      taxAmountPaise: Value(taxAmountPaise),
      lineTotalPaise: Value(lineTotalPaise),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory InvoiceItemRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvoiceItemRow(
      id: serializer.fromJson<String>(json['id']),
      invoiceId: serializer.fromJson<String>(json['invoiceId']),
      productServiceId: serializer.fromJson<String?>(json['productServiceId']),
      lineOrder: serializer.fromJson<int>(json['lineOrder']),
      nameSnapshot: serializer.fromJson<String>(json['nameSnapshot']),
      descriptionSnapshot:
          serializer.fromJson<String?>(json['descriptionSnapshot']),
      unitLabelSnapshot: serializer.fromJson<String>(json['unitLabelSnapshot']),
      quantityMilli: serializer.fromJson<int>(json['quantityMilli']),
      unitPricePaise: serializer.fromJson<int>(json['unitPricePaise']),
      grossAmountPaise: serializer.fromJson<int>(json['grossAmountPaise']),
      discountType: serializer.fromJson<String>(json['discountType']),
      discountInputPaise: serializer.fromJson<int?>(json['discountInputPaise']),
      discountRateBps: serializer.fromJson<int?>(json['discountRateBps']),
      discountPaise: serializer.fromJson<int>(json['discountPaise']),
      netBeforeInvoiceDiscountPaise:
          serializer.fromJson<int>(json['netBeforeInvoiceDiscountPaise']),
      invoiceDiscountSharePaise:
          serializer.fromJson<int>(json['invoiceDiscountSharePaise']),
      taxableAmountPaise: serializer.fromJson<int>(json['taxableAmountPaise']),
      hsnSac: serializer.fromJson<String?>(json['hsnSac']),
      gstRateBps: serializer.fromJson<int>(json['gstRateBps']),
      taxAmountPaise: serializer.fromJson<int>(json['taxAmountPaise']),
      lineTotalPaise: serializer.fromJson<int>(json['lineTotalPaise']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'invoiceId': serializer.toJson<String>(invoiceId),
      'productServiceId': serializer.toJson<String?>(productServiceId),
      'lineOrder': serializer.toJson<int>(lineOrder),
      'nameSnapshot': serializer.toJson<String>(nameSnapshot),
      'descriptionSnapshot': serializer.toJson<String?>(descriptionSnapshot),
      'unitLabelSnapshot': serializer.toJson<String>(unitLabelSnapshot),
      'quantityMilli': serializer.toJson<int>(quantityMilli),
      'unitPricePaise': serializer.toJson<int>(unitPricePaise),
      'grossAmountPaise': serializer.toJson<int>(grossAmountPaise),
      'discountType': serializer.toJson<String>(discountType),
      'discountInputPaise': serializer.toJson<int?>(discountInputPaise),
      'discountRateBps': serializer.toJson<int?>(discountRateBps),
      'discountPaise': serializer.toJson<int>(discountPaise),
      'netBeforeInvoiceDiscountPaise':
          serializer.toJson<int>(netBeforeInvoiceDiscountPaise),
      'invoiceDiscountSharePaise':
          serializer.toJson<int>(invoiceDiscountSharePaise),
      'taxableAmountPaise': serializer.toJson<int>(taxableAmountPaise),
      'hsnSac': serializer.toJson<String?>(hsnSac),
      'gstRateBps': serializer.toJson<int>(gstRateBps),
      'taxAmountPaise': serializer.toJson<int>(taxAmountPaise),
      'lineTotalPaise': serializer.toJson<int>(lineTotalPaise),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  InvoiceItemRow copyWith(
          {String? id,
          String? invoiceId,
          Value<String?> productServiceId = const Value.absent(),
          int? lineOrder,
          String? nameSnapshot,
          Value<String?> descriptionSnapshot = const Value.absent(),
          String? unitLabelSnapshot,
          int? quantityMilli,
          int? unitPricePaise,
          int? grossAmountPaise,
          String? discountType,
          Value<int?> discountInputPaise = const Value.absent(),
          Value<int?> discountRateBps = const Value.absent(),
          int? discountPaise,
          int? netBeforeInvoiceDiscountPaise,
          int? invoiceDiscountSharePaise,
          int? taxableAmountPaise,
          Value<String?> hsnSac = const Value.absent(),
          int? gstRateBps,
          int? taxAmountPaise,
          int? lineTotalPaise,
          int? createdAt,
          int? updatedAt}) =>
      InvoiceItemRow(
        id: id ?? this.id,
        invoiceId: invoiceId ?? this.invoiceId,
        productServiceId: productServiceId.present
            ? productServiceId.value
            : this.productServiceId,
        lineOrder: lineOrder ?? this.lineOrder,
        nameSnapshot: nameSnapshot ?? this.nameSnapshot,
        descriptionSnapshot: descriptionSnapshot.present
            ? descriptionSnapshot.value
            : this.descriptionSnapshot,
        unitLabelSnapshot: unitLabelSnapshot ?? this.unitLabelSnapshot,
        quantityMilli: quantityMilli ?? this.quantityMilli,
        unitPricePaise: unitPricePaise ?? this.unitPricePaise,
        grossAmountPaise: grossAmountPaise ?? this.grossAmountPaise,
        discountType: discountType ?? this.discountType,
        discountInputPaise: discountInputPaise.present
            ? discountInputPaise.value
            : this.discountInputPaise,
        discountRateBps: discountRateBps.present
            ? discountRateBps.value
            : this.discountRateBps,
        discountPaise: discountPaise ?? this.discountPaise,
        netBeforeInvoiceDiscountPaise:
            netBeforeInvoiceDiscountPaise ?? this.netBeforeInvoiceDiscountPaise,
        invoiceDiscountSharePaise:
            invoiceDiscountSharePaise ?? this.invoiceDiscountSharePaise,
        taxableAmountPaise: taxableAmountPaise ?? this.taxableAmountPaise,
        hsnSac: hsnSac.present ? hsnSac.value : this.hsnSac,
        gstRateBps: gstRateBps ?? this.gstRateBps,
        taxAmountPaise: taxAmountPaise ?? this.taxAmountPaise,
        lineTotalPaise: lineTotalPaise ?? this.lineTotalPaise,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  InvoiceItemRow copyWithCompanion(InvoiceItemsTableCompanion data) {
    return InvoiceItemRow(
      id: data.id.present ? data.id.value : this.id,
      invoiceId: data.invoiceId.present ? data.invoiceId.value : this.invoiceId,
      productServiceId: data.productServiceId.present
          ? data.productServiceId.value
          : this.productServiceId,
      lineOrder: data.lineOrder.present ? data.lineOrder.value : this.lineOrder,
      nameSnapshot: data.nameSnapshot.present
          ? data.nameSnapshot.value
          : this.nameSnapshot,
      descriptionSnapshot: data.descriptionSnapshot.present
          ? data.descriptionSnapshot.value
          : this.descriptionSnapshot,
      unitLabelSnapshot: data.unitLabelSnapshot.present
          ? data.unitLabelSnapshot.value
          : this.unitLabelSnapshot,
      quantityMilli: data.quantityMilli.present
          ? data.quantityMilli.value
          : this.quantityMilli,
      unitPricePaise: data.unitPricePaise.present
          ? data.unitPricePaise.value
          : this.unitPricePaise,
      grossAmountPaise: data.grossAmountPaise.present
          ? data.grossAmountPaise.value
          : this.grossAmountPaise,
      discountType: data.discountType.present
          ? data.discountType.value
          : this.discountType,
      discountInputPaise: data.discountInputPaise.present
          ? data.discountInputPaise.value
          : this.discountInputPaise,
      discountRateBps: data.discountRateBps.present
          ? data.discountRateBps.value
          : this.discountRateBps,
      discountPaise: data.discountPaise.present
          ? data.discountPaise.value
          : this.discountPaise,
      netBeforeInvoiceDiscountPaise: data.netBeforeInvoiceDiscountPaise.present
          ? data.netBeforeInvoiceDiscountPaise.value
          : this.netBeforeInvoiceDiscountPaise,
      invoiceDiscountSharePaise: data.invoiceDiscountSharePaise.present
          ? data.invoiceDiscountSharePaise.value
          : this.invoiceDiscountSharePaise,
      taxableAmountPaise: data.taxableAmountPaise.present
          ? data.taxableAmountPaise.value
          : this.taxableAmountPaise,
      hsnSac: data.hsnSac.present ? data.hsnSac.value : this.hsnSac,
      gstRateBps:
          data.gstRateBps.present ? data.gstRateBps.value : this.gstRateBps,
      taxAmountPaise: data.taxAmountPaise.present
          ? data.taxAmountPaise.value
          : this.taxAmountPaise,
      lineTotalPaise: data.lineTotalPaise.present
          ? data.lineTotalPaise.value
          : this.lineTotalPaise,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceItemRow(')
          ..write('id: $id, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('productServiceId: $productServiceId, ')
          ..write('lineOrder: $lineOrder, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('descriptionSnapshot: $descriptionSnapshot, ')
          ..write('unitLabelSnapshot: $unitLabelSnapshot, ')
          ..write('quantityMilli: $quantityMilli, ')
          ..write('unitPricePaise: $unitPricePaise, ')
          ..write('grossAmountPaise: $grossAmountPaise, ')
          ..write('discountType: $discountType, ')
          ..write('discountInputPaise: $discountInputPaise, ')
          ..write('discountRateBps: $discountRateBps, ')
          ..write('discountPaise: $discountPaise, ')
          ..write(
              'netBeforeInvoiceDiscountPaise: $netBeforeInvoiceDiscountPaise, ')
          ..write('invoiceDiscountSharePaise: $invoiceDiscountSharePaise, ')
          ..write('taxableAmountPaise: $taxableAmountPaise, ')
          ..write('hsnSac: $hsnSac, ')
          ..write('gstRateBps: $gstRateBps, ')
          ..write('taxAmountPaise: $taxAmountPaise, ')
          ..write('lineTotalPaise: $lineTotalPaise, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        invoiceId,
        productServiceId,
        lineOrder,
        nameSnapshot,
        descriptionSnapshot,
        unitLabelSnapshot,
        quantityMilli,
        unitPricePaise,
        grossAmountPaise,
        discountType,
        discountInputPaise,
        discountRateBps,
        discountPaise,
        netBeforeInvoiceDiscountPaise,
        invoiceDiscountSharePaise,
        taxableAmountPaise,
        hsnSac,
        gstRateBps,
        taxAmountPaise,
        lineTotalPaise,
        createdAt,
        updatedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvoiceItemRow &&
          other.id == this.id &&
          other.invoiceId == this.invoiceId &&
          other.productServiceId == this.productServiceId &&
          other.lineOrder == this.lineOrder &&
          other.nameSnapshot == this.nameSnapshot &&
          other.descriptionSnapshot == this.descriptionSnapshot &&
          other.unitLabelSnapshot == this.unitLabelSnapshot &&
          other.quantityMilli == this.quantityMilli &&
          other.unitPricePaise == this.unitPricePaise &&
          other.grossAmountPaise == this.grossAmountPaise &&
          other.discountType == this.discountType &&
          other.discountInputPaise == this.discountInputPaise &&
          other.discountRateBps == this.discountRateBps &&
          other.discountPaise == this.discountPaise &&
          other.netBeforeInvoiceDiscountPaise ==
              this.netBeforeInvoiceDiscountPaise &&
          other.invoiceDiscountSharePaise == this.invoiceDiscountSharePaise &&
          other.taxableAmountPaise == this.taxableAmountPaise &&
          other.hsnSac == this.hsnSac &&
          other.gstRateBps == this.gstRateBps &&
          other.taxAmountPaise == this.taxAmountPaise &&
          other.lineTotalPaise == this.lineTotalPaise &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class InvoiceItemsTableCompanion extends UpdateCompanion<InvoiceItemRow> {
  final Value<String> id;
  final Value<String> invoiceId;
  final Value<String?> productServiceId;
  final Value<int> lineOrder;
  final Value<String> nameSnapshot;
  final Value<String?> descriptionSnapshot;
  final Value<String> unitLabelSnapshot;
  final Value<int> quantityMilli;
  final Value<int> unitPricePaise;
  final Value<int> grossAmountPaise;
  final Value<String> discountType;
  final Value<int?> discountInputPaise;
  final Value<int?> discountRateBps;
  final Value<int> discountPaise;
  final Value<int> netBeforeInvoiceDiscountPaise;
  final Value<int> invoiceDiscountSharePaise;
  final Value<int> taxableAmountPaise;
  final Value<String?> hsnSac;
  final Value<int> gstRateBps;
  final Value<int> taxAmountPaise;
  final Value<int> lineTotalPaise;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const InvoiceItemsTableCompanion({
    this.id = const Value.absent(),
    this.invoiceId = const Value.absent(),
    this.productServiceId = const Value.absent(),
    this.lineOrder = const Value.absent(),
    this.nameSnapshot = const Value.absent(),
    this.descriptionSnapshot = const Value.absent(),
    this.unitLabelSnapshot = const Value.absent(),
    this.quantityMilli = const Value.absent(),
    this.unitPricePaise = const Value.absent(),
    this.grossAmountPaise = const Value.absent(),
    this.discountType = const Value.absent(),
    this.discountInputPaise = const Value.absent(),
    this.discountRateBps = const Value.absent(),
    this.discountPaise = const Value.absent(),
    this.netBeforeInvoiceDiscountPaise = const Value.absent(),
    this.invoiceDiscountSharePaise = const Value.absent(),
    this.taxableAmountPaise = const Value.absent(),
    this.hsnSac = const Value.absent(),
    this.gstRateBps = const Value.absent(),
    this.taxAmountPaise = const Value.absent(),
    this.lineTotalPaise = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvoiceItemsTableCompanion.insert({
    required String id,
    required String invoiceId,
    this.productServiceId = const Value.absent(),
    required int lineOrder,
    required String nameSnapshot,
    this.descriptionSnapshot = const Value.absent(),
    this.unitLabelSnapshot = const Value.absent(),
    required int quantityMilli,
    required int unitPricePaise,
    this.grossAmountPaise = const Value.absent(),
    this.discountType = const Value.absent(),
    this.discountInputPaise = const Value.absent(),
    this.discountRateBps = const Value.absent(),
    this.discountPaise = const Value.absent(),
    this.netBeforeInvoiceDiscountPaise = const Value.absent(),
    this.invoiceDiscountSharePaise = const Value.absent(),
    this.taxableAmountPaise = const Value.absent(),
    this.hsnSac = const Value.absent(),
    this.gstRateBps = const Value.absent(),
    this.taxAmountPaise = const Value.absent(),
    this.lineTotalPaise = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        invoiceId = Value(invoiceId),
        lineOrder = Value(lineOrder),
        nameSnapshot = Value(nameSnapshot),
        quantityMilli = Value(quantityMilli),
        unitPricePaise = Value(unitPricePaise),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<InvoiceItemRow> custom({
    Expression<String>? id,
    Expression<String>? invoiceId,
    Expression<String>? productServiceId,
    Expression<int>? lineOrder,
    Expression<String>? nameSnapshot,
    Expression<String>? descriptionSnapshot,
    Expression<String>? unitLabelSnapshot,
    Expression<int>? quantityMilli,
    Expression<int>? unitPricePaise,
    Expression<int>? grossAmountPaise,
    Expression<String>? discountType,
    Expression<int>? discountInputPaise,
    Expression<int>? discountRateBps,
    Expression<int>? discountPaise,
    Expression<int>? netBeforeInvoiceDiscountPaise,
    Expression<int>? invoiceDiscountSharePaise,
    Expression<int>? taxableAmountPaise,
    Expression<String>? hsnSac,
    Expression<int>? gstRateBps,
    Expression<int>? taxAmountPaise,
    Expression<int>? lineTotalPaise,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (invoiceId != null) 'invoice_id': invoiceId,
      if (productServiceId != null) 'product_service_id': productServiceId,
      if (lineOrder != null) 'line_order': lineOrder,
      if (nameSnapshot != null) 'name_snapshot': nameSnapshot,
      if (descriptionSnapshot != null)
        'description_snapshot': descriptionSnapshot,
      if (unitLabelSnapshot != null) 'unit_label_snapshot': unitLabelSnapshot,
      if (quantityMilli != null) 'quantity_milli': quantityMilli,
      if (unitPricePaise != null) 'unit_price_paise': unitPricePaise,
      if (grossAmountPaise != null) 'gross_amount_paise': grossAmountPaise,
      if (discountType != null) 'discount_type': discountType,
      if (discountInputPaise != null)
        'discount_input_paise': discountInputPaise,
      if (discountRateBps != null) 'discount_rate_bps': discountRateBps,
      if (discountPaise != null) 'discount_paise': discountPaise,
      if (netBeforeInvoiceDiscountPaise != null)
        'net_before_invoice_discount_paise': netBeforeInvoiceDiscountPaise,
      if (invoiceDiscountSharePaise != null)
        'invoice_discount_share_paise': invoiceDiscountSharePaise,
      if (taxableAmountPaise != null)
        'taxable_amount_paise': taxableAmountPaise,
      if (hsnSac != null) 'hsn_sac': hsnSac,
      if (gstRateBps != null) 'gst_rate_bps': gstRateBps,
      if (taxAmountPaise != null) 'tax_amount_paise': taxAmountPaise,
      if (lineTotalPaise != null) 'line_total_paise': lineTotalPaise,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvoiceItemsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? invoiceId,
      Value<String?>? productServiceId,
      Value<int>? lineOrder,
      Value<String>? nameSnapshot,
      Value<String?>? descriptionSnapshot,
      Value<String>? unitLabelSnapshot,
      Value<int>? quantityMilli,
      Value<int>? unitPricePaise,
      Value<int>? grossAmountPaise,
      Value<String>? discountType,
      Value<int?>? discountInputPaise,
      Value<int?>? discountRateBps,
      Value<int>? discountPaise,
      Value<int>? netBeforeInvoiceDiscountPaise,
      Value<int>? invoiceDiscountSharePaise,
      Value<int>? taxableAmountPaise,
      Value<String?>? hsnSac,
      Value<int>? gstRateBps,
      Value<int>? taxAmountPaise,
      Value<int>? lineTotalPaise,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int>? rowid}) {
    return InvoiceItemsTableCompanion(
      id: id ?? this.id,
      invoiceId: invoiceId ?? this.invoiceId,
      productServiceId: productServiceId ?? this.productServiceId,
      lineOrder: lineOrder ?? this.lineOrder,
      nameSnapshot: nameSnapshot ?? this.nameSnapshot,
      descriptionSnapshot: descriptionSnapshot ?? this.descriptionSnapshot,
      unitLabelSnapshot: unitLabelSnapshot ?? this.unitLabelSnapshot,
      quantityMilli: quantityMilli ?? this.quantityMilli,
      unitPricePaise: unitPricePaise ?? this.unitPricePaise,
      grossAmountPaise: grossAmountPaise ?? this.grossAmountPaise,
      discountType: discountType ?? this.discountType,
      discountInputPaise: discountInputPaise ?? this.discountInputPaise,
      discountRateBps: discountRateBps ?? this.discountRateBps,
      discountPaise: discountPaise ?? this.discountPaise,
      netBeforeInvoiceDiscountPaise:
          netBeforeInvoiceDiscountPaise ?? this.netBeforeInvoiceDiscountPaise,
      invoiceDiscountSharePaise:
          invoiceDiscountSharePaise ?? this.invoiceDiscountSharePaise,
      taxableAmountPaise: taxableAmountPaise ?? this.taxableAmountPaise,
      hsnSac: hsnSac ?? this.hsnSac,
      gstRateBps: gstRateBps ?? this.gstRateBps,
      taxAmountPaise: taxAmountPaise ?? this.taxAmountPaise,
      lineTotalPaise: lineTotalPaise ?? this.lineTotalPaise,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (invoiceId.present) {
      map['invoice_id'] = Variable<String>(invoiceId.value);
    }
    if (productServiceId.present) {
      map['product_service_id'] = Variable<String>(productServiceId.value);
    }
    if (lineOrder.present) {
      map['line_order'] = Variable<int>(lineOrder.value);
    }
    if (nameSnapshot.present) {
      map['name_snapshot'] = Variable<String>(nameSnapshot.value);
    }
    if (descriptionSnapshot.present) {
      map['description_snapshot'] = Variable<String>(descriptionSnapshot.value);
    }
    if (unitLabelSnapshot.present) {
      map['unit_label_snapshot'] = Variable<String>(unitLabelSnapshot.value);
    }
    if (quantityMilli.present) {
      map['quantity_milli'] = Variable<int>(quantityMilli.value);
    }
    if (unitPricePaise.present) {
      map['unit_price_paise'] = Variable<int>(unitPricePaise.value);
    }
    if (grossAmountPaise.present) {
      map['gross_amount_paise'] = Variable<int>(grossAmountPaise.value);
    }
    if (discountType.present) {
      map['discount_type'] = Variable<String>(discountType.value);
    }
    if (discountInputPaise.present) {
      map['discount_input_paise'] = Variable<int>(discountInputPaise.value);
    }
    if (discountRateBps.present) {
      map['discount_rate_bps'] = Variable<int>(discountRateBps.value);
    }
    if (discountPaise.present) {
      map['discount_paise'] = Variable<int>(discountPaise.value);
    }
    if (netBeforeInvoiceDiscountPaise.present) {
      map['net_before_invoice_discount_paise'] =
          Variable<int>(netBeforeInvoiceDiscountPaise.value);
    }
    if (invoiceDiscountSharePaise.present) {
      map['invoice_discount_share_paise'] =
          Variable<int>(invoiceDiscountSharePaise.value);
    }
    if (taxableAmountPaise.present) {
      map['taxable_amount_paise'] = Variable<int>(taxableAmountPaise.value);
    }
    if (hsnSac.present) {
      map['hsn_sac'] = Variable<String>(hsnSac.value);
    }
    if (gstRateBps.present) {
      map['gst_rate_bps'] = Variable<int>(gstRateBps.value);
    }
    if (taxAmountPaise.present) {
      map['tax_amount_paise'] = Variable<int>(taxAmountPaise.value);
    }
    if (lineTotalPaise.present) {
      map['line_total_paise'] = Variable<int>(lineTotalPaise.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceItemsTableCompanion(')
          ..write('id: $id, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('productServiceId: $productServiceId, ')
          ..write('lineOrder: $lineOrder, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('descriptionSnapshot: $descriptionSnapshot, ')
          ..write('unitLabelSnapshot: $unitLabelSnapshot, ')
          ..write('quantityMilli: $quantityMilli, ')
          ..write('unitPricePaise: $unitPricePaise, ')
          ..write('grossAmountPaise: $grossAmountPaise, ')
          ..write('discountType: $discountType, ')
          ..write('discountInputPaise: $discountInputPaise, ')
          ..write('discountRateBps: $discountRateBps, ')
          ..write('discountPaise: $discountPaise, ')
          ..write(
              'netBeforeInvoiceDiscountPaise: $netBeforeInvoiceDiscountPaise, ')
          ..write('invoiceDiscountSharePaise: $invoiceDiscountSharePaise, ')
          ..write('taxableAmountPaise: $taxableAmountPaise, ')
          ..write('hsnSac: $hsnSac, ')
          ..write('gstRateBps: $gstRateBps, ')
          ..write('taxAmountPaise: $taxAmountPaise, ')
          ..write('lineTotalPaise: $lineTotalPaise, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvoiceAdjustmentsTableTable extends InvoiceAdjustmentsTable
    with TableInfo<$InvoiceAdjustmentsTableTable, InvoiceAdjustmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoiceAdjustmentsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _invoiceIdMeta =
      const VerificationMeta('invoiceId');
  @override
  late final GeneratedColumn<String> invoiceId = GeneratedColumn<String>(
      'invoice_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL REFERENCES invoices(id) ON DELETE CASCADE');
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('additional_charge'));
  static const VerificationMeta _labelSnapshotMeta =
      const VerificationMeta('labelSnapshot');
  @override
  late final GeneratedColumn<String> labelSnapshot = GeneratedColumn<String>(
      'label_snapshot', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountPaiseMeta =
      const VerificationMeta('amountPaise');
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
      'amount_paise', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _taxableFlagMeta =
      const VerificationMeta('taxableFlag');
  @override
  late final GeneratedColumn<bool> taxableFlag = GeneratedColumn<bool>(
      'taxable_flag', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("taxable_flag" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, invoiceId, kind, labelSnapshot, amountPaise, taxableFlag, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoice_adjustments';
  @override
  VerificationContext validateIntegrity(
      Insertable<InvoiceAdjustmentRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('invoice_id')) {
      context.handle(_invoiceIdMeta,
          invoiceId.isAcceptableOrUnknown(data['invoice_id']!, _invoiceIdMeta));
    } else if (isInserting) {
      context.missing(_invoiceIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    }
    if (data.containsKey('label_snapshot')) {
      context.handle(
          _labelSnapshotMeta,
          labelSnapshot.isAcceptableOrUnknown(
              data['label_snapshot']!, _labelSnapshotMeta));
    } else if (isInserting) {
      context.missing(_labelSnapshotMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
          _amountPaiseMeta,
          amountPaise.isAcceptableOrUnknown(
              data['amount_paise']!, _amountPaiseMeta));
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('taxable_flag')) {
      context.handle(
          _taxableFlagMeta,
          taxableFlag.isAcceptableOrUnknown(
              data['taxable_flag']!, _taxableFlagMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InvoiceAdjustmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvoiceAdjustmentRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      invoiceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invoice_id'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      labelSnapshot: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}label_snapshot'])!,
      amountPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_paise'])!,
      taxableFlag: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}taxable_flag'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $InvoiceAdjustmentsTableTable createAlias(String alias) {
    return $InvoiceAdjustmentsTableTable(attachedDatabase, alias);
  }
}

class InvoiceAdjustmentRow extends DataClass
    implements Insertable<InvoiceAdjustmentRow> {
  final String id;
  final String invoiceId;
  final String kind;
  final String labelSnapshot;
  final int amountPaise;
  final bool taxableFlag;
  final int createdAt;
  const InvoiceAdjustmentRow(
      {required this.id,
      required this.invoiceId,
      required this.kind,
      required this.labelSnapshot,
      required this.amountPaise,
      required this.taxableFlag,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['invoice_id'] = Variable<String>(invoiceId);
    map['kind'] = Variable<String>(kind);
    map['label_snapshot'] = Variable<String>(labelSnapshot);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['taxable_flag'] = Variable<bool>(taxableFlag);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  InvoiceAdjustmentsTableCompanion toCompanion(bool nullToAbsent) {
    return InvoiceAdjustmentsTableCompanion(
      id: Value(id),
      invoiceId: Value(invoiceId),
      kind: Value(kind),
      labelSnapshot: Value(labelSnapshot),
      amountPaise: Value(amountPaise),
      taxableFlag: Value(taxableFlag),
      createdAt: Value(createdAt),
    );
  }

  factory InvoiceAdjustmentRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvoiceAdjustmentRow(
      id: serializer.fromJson<String>(json['id']),
      invoiceId: serializer.fromJson<String>(json['invoiceId']),
      kind: serializer.fromJson<String>(json['kind']),
      labelSnapshot: serializer.fromJson<String>(json['labelSnapshot']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      taxableFlag: serializer.fromJson<bool>(json['taxableFlag']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'invoiceId': serializer.toJson<String>(invoiceId),
      'kind': serializer.toJson<String>(kind),
      'labelSnapshot': serializer.toJson<String>(labelSnapshot),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'taxableFlag': serializer.toJson<bool>(taxableFlag),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  InvoiceAdjustmentRow copyWith(
          {String? id,
          String? invoiceId,
          String? kind,
          String? labelSnapshot,
          int? amountPaise,
          bool? taxableFlag,
          int? createdAt}) =>
      InvoiceAdjustmentRow(
        id: id ?? this.id,
        invoiceId: invoiceId ?? this.invoiceId,
        kind: kind ?? this.kind,
        labelSnapshot: labelSnapshot ?? this.labelSnapshot,
        amountPaise: amountPaise ?? this.amountPaise,
        taxableFlag: taxableFlag ?? this.taxableFlag,
        createdAt: createdAt ?? this.createdAt,
      );
  InvoiceAdjustmentRow copyWithCompanion(
      InvoiceAdjustmentsTableCompanion data) {
    return InvoiceAdjustmentRow(
      id: data.id.present ? data.id.value : this.id,
      invoiceId: data.invoiceId.present ? data.invoiceId.value : this.invoiceId,
      kind: data.kind.present ? data.kind.value : this.kind,
      labelSnapshot: data.labelSnapshot.present
          ? data.labelSnapshot.value
          : this.labelSnapshot,
      amountPaise:
          data.amountPaise.present ? data.amountPaise.value : this.amountPaise,
      taxableFlag:
          data.taxableFlag.present ? data.taxableFlag.value : this.taxableFlag,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceAdjustmentRow(')
          ..write('id: $id, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('kind: $kind, ')
          ..write('labelSnapshot: $labelSnapshot, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('taxableFlag: $taxableFlag, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, invoiceId, kind, labelSnapshot, amountPaise, taxableFlag, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvoiceAdjustmentRow &&
          other.id == this.id &&
          other.invoiceId == this.invoiceId &&
          other.kind == this.kind &&
          other.labelSnapshot == this.labelSnapshot &&
          other.amountPaise == this.amountPaise &&
          other.taxableFlag == this.taxableFlag &&
          other.createdAt == this.createdAt);
}

class InvoiceAdjustmentsTableCompanion
    extends UpdateCompanion<InvoiceAdjustmentRow> {
  final Value<String> id;
  final Value<String> invoiceId;
  final Value<String> kind;
  final Value<String> labelSnapshot;
  final Value<int> amountPaise;
  final Value<bool> taxableFlag;
  final Value<int> createdAt;
  final Value<int> rowid;
  const InvoiceAdjustmentsTableCompanion({
    this.id = const Value.absent(),
    this.invoiceId = const Value.absent(),
    this.kind = const Value.absent(),
    this.labelSnapshot = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.taxableFlag = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvoiceAdjustmentsTableCompanion.insert({
    required String id,
    required String invoiceId,
    this.kind = const Value.absent(),
    required String labelSnapshot,
    required int amountPaise,
    this.taxableFlag = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        invoiceId = Value(invoiceId),
        labelSnapshot = Value(labelSnapshot),
        amountPaise = Value(amountPaise),
        createdAt = Value(createdAt);
  static Insertable<InvoiceAdjustmentRow> custom({
    Expression<String>? id,
    Expression<String>? invoiceId,
    Expression<String>? kind,
    Expression<String>? labelSnapshot,
    Expression<int>? amountPaise,
    Expression<bool>? taxableFlag,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (invoiceId != null) 'invoice_id': invoiceId,
      if (kind != null) 'kind': kind,
      if (labelSnapshot != null) 'label_snapshot': labelSnapshot,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (taxableFlag != null) 'taxable_flag': taxableFlag,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvoiceAdjustmentsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? invoiceId,
      Value<String>? kind,
      Value<String>? labelSnapshot,
      Value<int>? amountPaise,
      Value<bool>? taxableFlag,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return InvoiceAdjustmentsTableCompanion(
      id: id ?? this.id,
      invoiceId: invoiceId ?? this.invoiceId,
      kind: kind ?? this.kind,
      labelSnapshot: labelSnapshot ?? this.labelSnapshot,
      amountPaise: amountPaise ?? this.amountPaise,
      taxableFlag: taxableFlag ?? this.taxableFlag,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (invoiceId.present) {
      map['invoice_id'] = Variable<String>(invoiceId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (labelSnapshot.present) {
      map['label_snapshot'] = Variable<String>(labelSnapshot.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (taxableFlag.present) {
      map['taxable_flag'] = Variable<bool>(taxableFlag.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceAdjustmentsTableCompanion(')
          ..write('id: $id, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('kind: $kind, ')
          ..write('labelSnapshot: $labelSnapshot, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('taxableFlag: $taxableFlag, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PaymentsTableTable extends PaymentsTable
    with TableInfo<$PaymentsTableTable, PaymentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL REFERENCES business_profile(id) ON DELETE RESTRICT');
  static const VerificationMeta _customerIdMeta =
      const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
      'customer_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NULL REFERENCES customers(id) ON DELETE SET NULL');
  static const VerificationMeta _paymentDateMeta =
      const VerificationMeta('paymentDate');
  @override
  late final GeneratedColumn<String> paymentDate = GeneratedColumn<String>(
      'payment_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountPaiseMeta =
      const VerificationMeta('amountPaise');
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
      'amount_paise', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _currencyCodeMeta =
      const VerificationMeta('currencyCode');
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
      'currency_code', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('INR'));
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
      'method', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _referenceMeta =
      const VerificationMeta('reference');
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
      'reference', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('recorded'));
  static const VerificationMeta _voidedAtMeta =
      const VerificationMeta('voidedAt');
  @override
  late final GeneratedColumn<int> voidedAt = GeneratedColumn<int>(
      'voided_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _voidReasonMeta =
      const VerificationMeta('voidReason');
  @override
  late final GeneratedColumn<String> voidReason = GeneratedColumn<String>(
      'void_reason', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _idempotencyKeyMeta =
      const VerificationMeta('idempotencyKey');
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
      'idempotency_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        customerId,
        paymentDate,
        amountPaise,
        currencyCode,
        method,
        reference,
        note,
        status,
        voidedAt,
        voidReason,
        idempotencyKey,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payments';
  @override
  VerificationContext validateIntegrity(Insertable<PaymentRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
          _customerIdMeta,
          customerId.isAcceptableOrUnknown(
              data['customer_id']!, _customerIdMeta));
    }
    if (data.containsKey('payment_date')) {
      context.handle(
          _paymentDateMeta,
          paymentDate.isAcceptableOrUnknown(
              data['payment_date']!, _paymentDateMeta));
    } else if (isInserting) {
      context.missing(_paymentDateMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
          _amountPaiseMeta,
          amountPaise.isAcceptableOrUnknown(
              data['amount_paise']!, _amountPaiseMeta));
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('currency_code')) {
      context.handle(
          _currencyCodeMeta,
          currencyCode.isAcceptableOrUnknown(
              data['currency_code']!, _currencyCodeMeta));
    }
    if (data.containsKey('method')) {
      context.handle(_methodMeta,
          method.isAcceptableOrUnknown(data['method']!, _methodMeta));
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('reference')) {
      context.handle(_referenceMeta,
          reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('voided_at')) {
      context.handle(_voidedAtMeta,
          voidedAt.isAcceptableOrUnknown(data['voided_at']!, _voidedAtMeta));
    }
    if (data.containsKey('void_reason')) {
      context.handle(
          _voidReasonMeta,
          voidReason.isAcceptableOrUnknown(
              data['void_reason']!, _voidReasonMeta));
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
          _idempotencyKeyMeta,
          idempotencyKey.isAcceptableOrUnknown(
              data['idempotency_key']!, _idempotencyKeyMeta));
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      customerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}customer_id']),
      paymentDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payment_date'])!,
      amountPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_paise'])!,
      currencyCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency_code'])!,
      method: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}method'])!,
      reference: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reference']),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      voidedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}voided_at']),
      voidReason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}void_reason']),
      idempotencyKey: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}idempotency_key'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $PaymentsTableTable createAlias(String alias) {
    return $PaymentsTableTable(attachedDatabase, alias);
  }
}

class PaymentRow extends DataClass implements Insertable<PaymentRow> {
  final String id;
  final String businessId;
  final String? customerId;
  final String paymentDate;
  final int amountPaise;
  final String currencyCode;
  final String method;
  final String? reference;
  final String? note;
  final String status;
  final int? voidedAt;
  final String? voidReason;
  final String idempotencyKey;
  final int createdAt;
  final int updatedAt;
  const PaymentRow(
      {required this.id,
      required this.businessId,
      this.customerId,
      required this.paymentDate,
      required this.amountPaise,
      required this.currencyCode,
      required this.method,
      this.reference,
      this.note,
      required this.status,
      this.voidedAt,
      this.voidReason,
      required this.idempotencyKey,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    map['payment_date'] = Variable<String>(paymentDate);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['currency_code'] = Variable<String>(currencyCode);
    map['method'] = Variable<String>(method);
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || voidedAt != null) {
      map['voided_at'] = Variable<int>(voidedAt);
    }
    if (!nullToAbsent || voidReason != null) {
      map['void_reason'] = Variable<String>(voidReason);
    }
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  PaymentsTableCompanion toCompanion(bool nullToAbsent) {
    return PaymentsTableCompanion(
      id: Value(id),
      businessId: Value(businessId),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      paymentDate: Value(paymentDate),
      amountPaise: Value(amountPaise),
      currencyCode: Value(currencyCode),
      method: Value(method),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      status: Value(status),
      voidedAt: voidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(voidedAt),
      voidReason: voidReason == null && nullToAbsent
          ? const Value.absent()
          : Value(voidReason),
      idempotencyKey: Value(idempotencyKey),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PaymentRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      paymentDate: serializer.fromJson<String>(json['paymentDate']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      currencyCode: serializer.fromJson<String>(json['currencyCode']),
      method: serializer.fromJson<String>(json['method']),
      reference: serializer.fromJson<String?>(json['reference']),
      note: serializer.fromJson<String?>(json['note']),
      status: serializer.fromJson<String>(json['status']),
      voidedAt: serializer.fromJson<int?>(json['voidedAt']),
      voidReason: serializer.fromJson<String?>(json['voidReason']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'customerId': serializer.toJson<String?>(customerId),
      'paymentDate': serializer.toJson<String>(paymentDate),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'currencyCode': serializer.toJson<String>(currencyCode),
      'method': serializer.toJson<String>(method),
      'reference': serializer.toJson<String?>(reference),
      'note': serializer.toJson<String?>(note),
      'status': serializer.toJson<String>(status),
      'voidedAt': serializer.toJson<int?>(voidedAt),
      'voidReason': serializer.toJson<String?>(voidReason),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  PaymentRow copyWith(
          {String? id,
          String? businessId,
          Value<String?> customerId = const Value.absent(),
          String? paymentDate,
          int? amountPaise,
          String? currencyCode,
          String? method,
          Value<String?> reference = const Value.absent(),
          Value<String?> note = const Value.absent(),
          String? status,
          Value<int?> voidedAt = const Value.absent(),
          Value<String?> voidReason = const Value.absent(),
          String? idempotencyKey,
          int? createdAt,
          int? updatedAt}) =>
      PaymentRow(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        customerId: customerId.present ? customerId.value : this.customerId,
        paymentDate: paymentDate ?? this.paymentDate,
        amountPaise: amountPaise ?? this.amountPaise,
        currencyCode: currencyCode ?? this.currencyCode,
        method: method ?? this.method,
        reference: reference.present ? reference.value : this.reference,
        note: note.present ? note.value : this.note,
        status: status ?? this.status,
        voidedAt: voidedAt.present ? voidedAt.value : this.voidedAt,
        voidReason: voidReason.present ? voidReason.value : this.voidReason,
        idempotencyKey: idempotencyKey ?? this.idempotencyKey,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  PaymentRow copyWithCompanion(PaymentsTableCompanion data) {
    return PaymentRow(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      customerId:
          data.customerId.present ? data.customerId.value : this.customerId,
      paymentDate:
          data.paymentDate.present ? data.paymentDate.value : this.paymentDate,
      amountPaise:
          data.amountPaise.present ? data.amountPaise.value : this.amountPaise,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      method: data.method.present ? data.method.value : this.method,
      reference: data.reference.present ? data.reference.value : this.reference,
      note: data.note.present ? data.note.value : this.note,
      status: data.status.present ? data.status.value : this.status,
      voidedAt: data.voidedAt.present ? data.voidedAt.value : this.voidedAt,
      voidReason:
          data.voidReason.present ? data.voidReason.value : this.voidReason,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('customerId: $customerId, ')
          ..write('paymentDate: $paymentDate, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('method: $method, ')
          ..write('reference: $reference, ')
          ..write('note: $note, ')
          ..write('status: $status, ')
          ..write('voidedAt: $voidedAt, ')
          ..write('voidReason: $voidReason, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      businessId,
      customerId,
      paymentDate,
      amountPaise,
      currencyCode,
      method,
      reference,
      note,
      status,
      voidedAt,
      voidReason,
      idempotencyKey,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.customerId == this.customerId &&
          other.paymentDate == this.paymentDate &&
          other.amountPaise == this.amountPaise &&
          other.currencyCode == this.currencyCode &&
          other.method == this.method &&
          other.reference == this.reference &&
          other.note == this.note &&
          other.status == this.status &&
          other.voidedAt == this.voidedAt &&
          other.voidReason == this.voidReason &&
          other.idempotencyKey == this.idempotencyKey &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PaymentsTableCompanion extends UpdateCompanion<PaymentRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String?> customerId;
  final Value<String> paymentDate;
  final Value<int> amountPaise;
  final Value<String> currencyCode;
  final Value<String> method;
  final Value<String?> reference;
  final Value<String?> note;
  final Value<String> status;
  final Value<int?> voidedAt;
  final Value<String?> voidReason;
  final Value<String> idempotencyKey;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const PaymentsTableCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.paymentDate = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.method = const Value.absent(),
    this.reference = const Value.absent(),
    this.note = const Value.absent(),
    this.status = const Value.absent(),
    this.voidedAt = const Value.absent(),
    this.voidReason = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaymentsTableCompanion.insert({
    required String id,
    required String businessId,
    this.customerId = const Value.absent(),
    required String paymentDate,
    required int amountPaise,
    this.currencyCode = const Value.absent(),
    required String method,
    this.reference = const Value.absent(),
    this.note = const Value.absent(),
    this.status = const Value.absent(),
    this.voidedAt = const Value.absent(),
    this.voidReason = const Value.absent(),
    required String idempotencyKey,
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        paymentDate = Value(paymentDate),
        amountPaise = Value(amountPaise),
        method = Value(method),
        idempotencyKey = Value(idempotencyKey),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<PaymentRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? customerId,
    Expression<String>? paymentDate,
    Expression<int>? amountPaise,
    Expression<String>? currencyCode,
    Expression<String>? method,
    Expression<String>? reference,
    Expression<String>? note,
    Expression<String>? status,
    Expression<int>? voidedAt,
    Expression<String>? voidReason,
    Expression<String>? idempotencyKey,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (customerId != null) 'customer_id': customerId,
      if (paymentDate != null) 'payment_date': paymentDate,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (method != null) 'method': method,
      if (reference != null) 'reference': reference,
      if (note != null) 'note': note,
      if (status != null) 'status': status,
      if (voidedAt != null) 'voided_at': voidedAt,
      if (voidReason != null) 'void_reason': voidReason,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaymentsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String?>? customerId,
      Value<String>? paymentDate,
      Value<int>? amountPaise,
      Value<String>? currencyCode,
      Value<String>? method,
      Value<String?>? reference,
      Value<String?>? note,
      Value<String>? status,
      Value<int?>? voidedAt,
      Value<String?>? voidReason,
      Value<String>? idempotencyKey,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int>? rowid}) {
    return PaymentsTableCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      customerId: customerId ?? this.customerId,
      paymentDate: paymentDate ?? this.paymentDate,
      amountPaise: amountPaise ?? this.amountPaise,
      currencyCode: currencyCode ?? this.currencyCode,
      method: method ?? this.method,
      reference: reference ?? this.reference,
      note: note ?? this.note,
      status: status ?? this.status,
      voidedAt: voidedAt ?? this.voidedAt,
      voidReason: voidReason ?? this.voidReason,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (paymentDate.present) {
      map['payment_date'] = Variable<String>(paymentDate.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (voidedAt.present) {
      map['voided_at'] = Variable<int>(voidedAt.value);
    }
    if (voidReason.present) {
      map['void_reason'] = Variable<String>(voidReason.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentsTableCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('customerId: $customerId, ')
          ..write('paymentDate: $paymentDate, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('method: $method, ')
          ..write('reference: $reference, ')
          ..write('note: $note, ')
          ..write('status: $status, ')
          ..write('voidedAt: $voidedAt, ')
          ..write('voidReason: $voidReason, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PaymentAllocationsTableTable extends PaymentAllocationsTable
    with TableInfo<$PaymentAllocationsTableTable, PaymentAllocationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentAllocationsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _paymentIdMeta =
      const VerificationMeta('paymentId');
  @override
  late final GeneratedColumn<String> paymentId = GeneratedColumn<String>(
      'payment_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL REFERENCES payments(id) ON DELETE RESTRICT');
  static const VerificationMeta _invoiceIdMeta =
      const VerificationMeta('invoiceId');
  @override
  late final GeneratedColumn<String> invoiceId = GeneratedColumn<String>(
      'invoice_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL REFERENCES invoices(id) ON DELETE RESTRICT');
  static const VerificationMeta _amountPaiseMeta =
      const VerificationMeta('amountPaise');
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
      'amount_paise', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, paymentId, invoiceId, amountPaise, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payment_allocations';
  @override
  VerificationContext validateIntegrity(
      Insertable<PaymentAllocationRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('payment_id')) {
      context.handle(_paymentIdMeta,
          paymentId.isAcceptableOrUnknown(data['payment_id']!, _paymentIdMeta));
    } else if (isInserting) {
      context.missing(_paymentIdMeta);
    }
    if (data.containsKey('invoice_id')) {
      context.handle(_invoiceIdMeta,
          invoiceId.isAcceptableOrUnknown(data['invoice_id']!, _invoiceIdMeta));
    } else if (isInserting) {
      context.missing(_invoiceIdMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
          _amountPaiseMeta,
          amountPaise.isAcceptableOrUnknown(
              data['amount_paise']!, _amountPaiseMeta));
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentAllocationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentAllocationRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      paymentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payment_id'])!,
      invoiceId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invoice_id'])!,
      amountPaise: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount_paise'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $PaymentAllocationsTableTable createAlias(String alias) {
    return $PaymentAllocationsTableTable(attachedDatabase, alias);
  }
}

class PaymentAllocationRow extends DataClass
    implements Insertable<PaymentAllocationRow> {
  final String id;
  final String paymentId;
  final String invoiceId;
  final int amountPaise;
  final int createdAt;
  const PaymentAllocationRow(
      {required this.id,
      required this.paymentId,
      required this.invoiceId,
      required this.amountPaise,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['payment_id'] = Variable<String>(paymentId);
    map['invoice_id'] = Variable<String>(invoiceId);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  PaymentAllocationsTableCompanion toCompanion(bool nullToAbsent) {
    return PaymentAllocationsTableCompanion(
      id: Value(id),
      paymentId: Value(paymentId),
      invoiceId: Value(invoiceId),
      amountPaise: Value(amountPaise),
      createdAt: Value(createdAt),
    );
  }

  factory PaymentAllocationRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentAllocationRow(
      id: serializer.fromJson<String>(json['id']),
      paymentId: serializer.fromJson<String>(json['paymentId']),
      invoiceId: serializer.fromJson<String>(json['invoiceId']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'paymentId': serializer.toJson<String>(paymentId),
      'invoiceId': serializer.toJson<String>(invoiceId),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  PaymentAllocationRow copyWith(
          {String? id,
          String? paymentId,
          String? invoiceId,
          int? amountPaise,
          int? createdAt}) =>
      PaymentAllocationRow(
        id: id ?? this.id,
        paymentId: paymentId ?? this.paymentId,
        invoiceId: invoiceId ?? this.invoiceId,
        amountPaise: amountPaise ?? this.amountPaise,
        createdAt: createdAt ?? this.createdAt,
      );
  PaymentAllocationRow copyWithCompanion(
      PaymentAllocationsTableCompanion data) {
    return PaymentAllocationRow(
      id: data.id.present ? data.id.value : this.id,
      paymentId: data.paymentId.present ? data.paymentId.value : this.paymentId,
      invoiceId: data.invoiceId.present ? data.invoiceId.value : this.invoiceId,
      amountPaise:
          data.amountPaise.present ? data.amountPaise.value : this.amountPaise,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentAllocationRow(')
          ..write('id: $id, ')
          ..write('paymentId: $paymentId, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, paymentId, invoiceId, amountPaise, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentAllocationRow &&
          other.id == this.id &&
          other.paymentId == this.paymentId &&
          other.invoiceId == this.invoiceId &&
          other.amountPaise == this.amountPaise &&
          other.createdAt == this.createdAt);
}

class PaymentAllocationsTableCompanion
    extends UpdateCompanion<PaymentAllocationRow> {
  final Value<String> id;
  final Value<String> paymentId;
  final Value<String> invoiceId;
  final Value<int> amountPaise;
  final Value<int> createdAt;
  final Value<int> rowid;
  const PaymentAllocationsTableCompanion({
    this.id = const Value.absent(),
    this.paymentId = const Value.absent(),
    this.invoiceId = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaymentAllocationsTableCompanion.insert({
    required String id,
    required String paymentId,
    required String invoiceId,
    required int amountPaise,
    required int createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        paymentId = Value(paymentId),
        invoiceId = Value(invoiceId),
        amountPaise = Value(amountPaise),
        createdAt = Value(createdAt);
  static Insertable<PaymentAllocationRow> custom({
    Expression<String>? id,
    Expression<String>? paymentId,
    Expression<String>? invoiceId,
    Expression<int>? amountPaise,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (paymentId != null) 'payment_id': paymentId,
      if (invoiceId != null) 'invoice_id': invoiceId,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaymentAllocationsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? paymentId,
      Value<String>? invoiceId,
      Value<int>? amountPaise,
      Value<int>? createdAt,
      Value<int>? rowid}) {
    return PaymentAllocationsTableCompanion(
      id: id ?? this.id,
      paymentId: paymentId ?? this.paymentId,
      invoiceId: invoiceId ?? this.invoiceId,
      amountPaise: amountPaise ?? this.amountPaise,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (paymentId.present) {
      map['payment_id'] = Variable<String>(paymentId.value);
    }
    if (invoiceId.present) {
      map['invoice_id'] = Variable<String>(invoiceId.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentAllocationsTableCompanion(')
          ..write('id: $id, ')
          ..write('paymentId: $paymentId, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL REFERENCES business_profile(id) ON DELETE CASCADE');
  static const VerificationMeta _settingKeyMeta =
      const VerificationMeta('settingKey');
  @override
  late final GeneratedColumn<String> settingKey = GeneratedColumn<String>(
      'setting_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueJsonMeta =
      const VerificationMeta('valueJson');
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
      'value_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [businessId, settingKey, valueJson, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(Insertable<AppSettingRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('setting_key')) {
      context.handle(
          _settingKeyMeta,
          settingKey.isAcceptableOrUnknown(
              data['setting_key']!, _settingKeyMeta));
    } else if (isInserting) {
      context.missing(_settingKeyMeta);
    }
    if (data.containsKey('value_json')) {
      context.handle(_valueJsonMeta,
          valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta));
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {businessId, settingKey};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      settingKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}setting_key'])!,
      valueJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value_json'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String businessId;
  final String settingKey;
  final String valueJson;
  final int createdAt;
  final int updatedAt;
  const AppSettingRow(
      {required this.businessId,
      required this.settingKey,
      required this.valueJson,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['business_id'] = Variable<String>(businessId);
    map['setting_key'] = Variable<String>(settingKey);
    map['value_json'] = Variable<String>(valueJson);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      businessId: Value(businessId),
      settingKey: Value(settingKey),
      valueJson: Value(valueJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSettingRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      businessId: serializer.fromJson<String>(json['businessId']),
      settingKey: serializer.fromJson<String>(json['settingKey']),
      valueJson: serializer.fromJson<String>(json['valueJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'businessId': serializer.toJson<String>(businessId),
      'settingKey': serializer.toJson<String>(settingKey),
      'valueJson': serializer.toJson<String>(valueJson),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AppSettingRow copyWith(
          {String? businessId,
          String? settingKey,
          String? valueJson,
          int? createdAt,
          int? updatedAt}) =>
      AppSettingRow(
        businessId: businessId ?? this.businessId,
        settingKey: settingKey ?? this.settingKey,
        valueJson: valueJson ?? this.valueJson,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppSettingRow copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingRow(
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      settingKey:
          data.settingKey.present ? data.settingKey.value : this.settingKey,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('businessId: $businessId, ')
          ..write('settingKey: $settingKey, ')
          ..write('valueJson: $valueJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(businessId, settingKey, valueJson, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.businessId == this.businessId &&
          other.settingKey == this.settingKey &&
          other.valueJson == this.valueJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> businessId;
  final Value<String> settingKey;
  final Value<String> valueJson;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AppSettingsTableCompanion({
    this.businessId = const Value.absent(),
    this.settingKey = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    required String businessId,
    required String settingKey,
    required String valueJson,
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  })  : businessId = Value(businessId),
        settingKey = Value(settingKey),
        valueJson = Value(valueJson),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<AppSettingRow> custom({
    Expression<String>? businessId,
    Expression<String>? settingKey,
    Expression<String>? valueJson,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (businessId != null) 'business_id': businessId,
      if (settingKey != null) 'setting_key': settingKey,
      if (valueJson != null) 'value_json': valueJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsTableCompanion copyWith(
      {Value<String>? businessId,
      Value<String>? settingKey,
      Value<String>? valueJson,
      Value<int>? createdAt,
      Value<int>? updatedAt,
      Value<int>? rowid}) {
    return AppSettingsTableCompanion(
      businessId: businessId ?? this.businessId,
      settingKey: settingKey ?? this.settingKey,
      valueJson: valueJson ?? this.valueJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (settingKey.present) {
      map['setting_key'] = Variable<String>(settingKey.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('businessId: $businessId, ')
          ..write('settingKey: $settingKey, ')
          ..write('valueJson: $valueJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BusinessProfileTableTable businessProfileTable =
      $BusinessProfileTableTable(this);
  late final $InvoiceSequencesTableTable invoiceSequencesTable =
      $InvoiceSequencesTableTable(this);
  late final $CustomersTableTable customersTable = $CustomersTableTable(this);
  late final $ProductsServicesTableTable productsServicesTable =
      $ProductsServicesTableTable(this);
  late final $InvoicesTableTable invoicesTable = $InvoicesTableTable(this);
  late final $InvoiceItemsTableTable invoiceItemsTable =
      $InvoiceItemsTableTable(this);
  late final $InvoiceAdjustmentsTableTable invoiceAdjustmentsTable =
      $InvoiceAdjustmentsTableTable(this);
  late final $PaymentsTableTable paymentsTable = $PaymentsTableTable(this);
  late final $PaymentAllocationsTableTable paymentAllocationsTable =
      $PaymentAllocationsTableTable(this);
  late final $AppSettingsTableTable appSettingsTable =
      $AppSettingsTableTable(this);
  late final Index customersBusinessArchivedName = Index(
      'customers_business_archived_name',
      'CREATE INDEX customers_business_archived_name ON customers (business_id, is_archived, display_name)');
  late final Index customersBusinessPhone = Index('customers_business_phone',
      'CREATE INDEX customers_business_phone ON customers (business_id, phone)');
  late final Index productsServicesBusinessArchivedName = Index(
      'products_services_business_archived_name',
      'CREATE INDEX products_services_business_archived_name ON products_services (business_id, is_archived, name)');
  late final Index invoicesBusinessStatusDate = Index(
      'invoices_business_status_date',
      'CREATE INDEX invoices_business_status_date ON invoices (business_id, status, invoice_date)');
  late final Index invoicesBusinessDueDate = Index('invoices_business_due_date',
      'CREATE INDEX invoices_business_due_date ON invoices (business_id, due_date)');
  late final Index invoicesBusinessCustomerId = Index(
      'invoices_business_customer_id',
      'CREATE INDEX invoices_business_customer_id ON invoices (business_id, customer_id)');
  late final Index invoiceItemsInvoiceOrder = Index(
      'invoice_items_invoice_order',
      'CREATE UNIQUE INDEX invoice_items_invoice_order ON invoice_items (invoice_id, line_order)');
  late final Index invoiceItemsProductService = Index(
      'invoice_items_product_service',
      'CREATE INDEX invoice_items_product_service ON invoice_items (product_service_id)');
  late final Index invoiceAdjustmentsInvoiceId = Index(
      'invoice_adjustments_invoice_id',
      'CREATE INDEX invoice_adjustments_invoice_id ON invoice_adjustments (invoice_id)');
  late final Index paymentsBusinessIdempotency = Index(
      'payments_business_idempotency',
      'CREATE UNIQUE INDEX payments_business_idempotency ON payments (business_id, idempotency_key)');
  late final Index paymentsBusinessDate = Index('payments_business_date',
      'CREATE INDEX payments_business_date ON payments (business_id, payment_date)');
  late final Index paymentsCustomerDate = Index('payments_customer_date',
      'CREATE INDEX payments_customer_date ON payments (customer_id, payment_date)');
  late final Index paymentAllocationsPaymentInvoice = Index(
      'payment_allocations_payment_invoice',
      'CREATE UNIQUE INDEX payment_allocations_payment_invoice ON payment_allocations (payment_id, invoice_id)');
  late final Index paymentAllocationsInvoiceId = Index(
      'payment_allocations_invoice_id',
      'CREATE INDEX payment_allocations_invoice_id ON payment_allocations (invoice_id)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        businessProfileTable,
        invoiceSequencesTable,
        customersTable,
        productsServicesTable,
        invoicesTable,
        invoiceItemsTable,
        invoiceAdjustmentsTable,
        paymentsTable,
        paymentAllocationsTable,
        appSettingsTable,
        customersBusinessArchivedName,
        customersBusinessPhone,
        productsServicesBusinessArchivedName,
        invoicesBusinessStatusDate,
        invoicesBusinessDueDate,
        invoicesBusinessCustomerId,
        invoiceItemsInvoiceOrder,
        invoiceItemsProductService,
        invoiceAdjustmentsInvoiceId,
        paymentsBusinessIdempotency,
        paymentsBusinessDate,
        paymentsCustomerDate,
        paymentAllocationsPaymentInvoice,
        paymentAllocationsInvoiceId
      ];
}

typedef $$BusinessProfileTableTableCreateCompanionBuilder
    = BusinessProfileTableCompanion Function({
  required String id,
  Value<String> businessName,
  Value<String?> phone,
  Value<String?> email,
  Value<String?> addressLine1,
  Value<String?> addressLine2,
  Value<String?> city,
  Value<String?> stateRegion,
  Value<String?> postalCode,
  Value<String> countryCode,
  Value<String> currencyCode,
  Value<String> invoicePrefix,
  Value<String?> defaultTerms,
  Value<String?> logoRelativePath,
  Value<String?> gstin,
  Value<String?> signatureImage,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$BusinessProfileTableTableUpdateCompanionBuilder
    = BusinessProfileTableCompanion Function({
  Value<String> id,
  Value<String> businessName,
  Value<String?> phone,
  Value<String?> email,
  Value<String?> addressLine1,
  Value<String?> addressLine2,
  Value<String?> city,
  Value<String?> stateRegion,
  Value<String?> postalCode,
  Value<String> countryCode,
  Value<String> currencyCode,
  Value<String> invoicePrefix,
  Value<String?> defaultTerms,
  Value<String?> logoRelativePath,
  Value<String?> gstin,
  Value<String?> signatureImage,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$BusinessProfileTableTableFilterComposer
    extends Composer<_$AppDatabase, $BusinessProfileTableTable> {
  $$BusinessProfileTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessName => $composableBuilder(
      column: $table.businessName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get addressLine1 => $composableBuilder(
      column: $table.addressLine1, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get addressLine2 => $composableBuilder(
      column: $table.addressLine2, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stateRegion => $composableBuilder(
      column: $table.stateRegion, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get postalCode => $composableBuilder(
      column: $table.postalCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get invoicePrefix => $composableBuilder(
      column: $table.invoicePrefix, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get defaultTerms => $composableBuilder(
      column: $table.defaultTerms, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logoRelativePath => $composableBuilder(
      column: $table.logoRelativePath,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gstin => $composableBuilder(
      column: $table.gstin, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get signatureImage => $composableBuilder(
      column: $table.signatureImage,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$BusinessProfileTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BusinessProfileTableTable> {
  $$BusinessProfileTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessName => $composableBuilder(
      column: $table.businessName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get addressLine1 => $composableBuilder(
      column: $table.addressLine1,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get addressLine2 => $composableBuilder(
      column: $table.addressLine2,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stateRegion => $composableBuilder(
      column: $table.stateRegion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get postalCode => $composableBuilder(
      column: $table.postalCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get invoicePrefix => $composableBuilder(
      column: $table.invoicePrefix,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get defaultTerms => $composableBuilder(
      column: $table.defaultTerms,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logoRelativePath => $composableBuilder(
      column: $table.logoRelativePath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gstin => $composableBuilder(
      column: $table.gstin, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get signatureImage => $composableBuilder(
      column: $table.signatureImage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$BusinessProfileTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BusinessProfileTableTable> {
  $$BusinessProfileTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessName => $composableBuilder(
      column: $table.businessName, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get addressLine1 => $composableBuilder(
      column: $table.addressLine1, builder: (column) => column);

  GeneratedColumn<String> get addressLine2 => $composableBuilder(
      column: $table.addressLine2, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get stateRegion => $composableBuilder(
      column: $table.stateRegion, builder: (column) => column);

  GeneratedColumn<String> get postalCode => $composableBuilder(
      column: $table.postalCode, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => column);

  GeneratedColumn<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode, builder: (column) => column);

  GeneratedColumn<String> get invoicePrefix => $composableBuilder(
      column: $table.invoicePrefix, builder: (column) => column);

  GeneratedColumn<String> get defaultTerms => $composableBuilder(
      column: $table.defaultTerms, builder: (column) => column);

  GeneratedColumn<String> get logoRelativePath => $composableBuilder(
      column: $table.logoRelativePath, builder: (column) => column);

  GeneratedColumn<String> get gstin =>
      $composableBuilder(column: $table.gstin, builder: (column) => column);

  GeneratedColumn<String> get signatureImage => $composableBuilder(
      column: $table.signatureImage, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$BusinessProfileTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BusinessProfileTableTable,
    BusinessProfileRow,
    $$BusinessProfileTableTableFilterComposer,
    $$BusinessProfileTableTableOrderingComposer,
    $$BusinessProfileTableTableAnnotationComposer,
    $$BusinessProfileTableTableCreateCompanionBuilder,
    $$BusinessProfileTableTableUpdateCompanionBuilder,
    (
      BusinessProfileRow,
      BaseReferences<_$AppDatabase, $BusinessProfileTableTable,
          BusinessProfileRow>
    ),
    BusinessProfileRow,
    PrefetchHooks Function()> {
  $$BusinessProfileTableTableTableManager(
      _$AppDatabase db, $BusinessProfileTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BusinessProfileTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BusinessProfileTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BusinessProfileTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessName = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> addressLine1 = const Value.absent(),
            Value<String?> addressLine2 = const Value.absent(),
            Value<String?> city = const Value.absent(),
            Value<String?> stateRegion = const Value.absent(),
            Value<String?> postalCode = const Value.absent(),
            Value<String> countryCode = const Value.absent(),
            Value<String> currencyCode = const Value.absent(),
            Value<String> invoicePrefix = const Value.absent(),
            Value<String?> defaultTerms = const Value.absent(),
            Value<String?> logoRelativePath = const Value.absent(),
            Value<String?> gstin = const Value.absent(),
            Value<String?> signatureImage = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BusinessProfileTableCompanion(
            id: id,
            businessName: businessName,
            phone: phone,
            email: email,
            addressLine1: addressLine1,
            addressLine2: addressLine2,
            city: city,
            stateRegion: stateRegion,
            postalCode: postalCode,
            countryCode: countryCode,
            currencyCode: currencyCode,
            invoicePrefix: invoicePrefix,
            defaultTerms: defaultTerms,
            logoRelativePath: logoRelativePath,
            gstin: gstin,
            signatureImage: signatureImage,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String> businessName = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> addressLine1 = const Value.absent(),
            Value<String?> addressLine2 = const Value.absent(),
            Value<String?> city = const Value.absent(),
            Value<String?> stateRegion = const Value.absent(),
            Value<String?> postalCode = const Value.absent(),
            Value<String> countryCode = const Value.absent(),
            Value<String> currencyCode = const Value.absent(),
            Value<String> invoicePrefix = const Value.absent(),
            Value<String?> defaultTerms = const Value.absent(),
            Value<String?> logoRelativePath = const Value.absent(),
            Value<String?> gstin = const Value.absent(),
            Value<String?> signatureImage = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              BusinessProfileTableCompanion.insert(
            id: id,
            businessName: businessName,
            phone: phone,
            email: email,
            addressLine1: addressLine1,
            addressLine2: addressLine2,
            city: city,
            stateRegion: stateRegion,
            postalCode: postalCode,
            countryCode: countryCode,
            currencyCode: currencyCode,
            invoicePrefix: invoicePrefix,
            defaultTerms: defaultTerms,
            logoRelativePath: logoRelativePath,
            gstin: gstin,
            signatureImage: signatureImage,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$BusinessProfileTableTable, BusinessProfileRow>(
                        table),
                    BaseReferences<_$AppDatabase, $BusinessProfileTableTable,
                        BusinessProfileRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BusinessProfileTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $BusinessProfileTableTable,
        BusinessProfileRow,
        $$BusinessProfileTableTableFilterComposer,
        $$BusinessProfileTableTableOrderingComposer,
        $$BusinessProfileTableTableAnnotationComposer,
        $$BusinessProfileTableTableCreateCompanionBuilder,
        $$BusinessProfileTableTableUpdateCompanionBuilder,
        (
          BusinessProfileRow,
          BaseReferences<_$AppDatabase, $BusinessProfileTableTable,
              BusinessProfileRow>
        ),
        BusinessProfileRow,
        PrefetchHooks Function()>;
typedef $$InvoiceSequencesTableTableCreateCompanionBuilder
    = InvoiceSequencesTableCompanion Function({
  required String businessId,
  Value<int> nextValue,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$InvoiceSequencesTableTableUpdateCompanionBuilder
    = InvoiceSequencesTableCompanion Function({
  Value<String> businessId,
  Value<int> nextValue,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$InvoiceSequencesTableTableFilterComposer
    extends Composer<_$AppDatabase, $InvoiceSequencesTableTable> {
  $$InvoiceSequencesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get nextValue => $composableBuilder(
      column: $table.nextValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$InvoiceSequencesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $InvoiceSequencesTableTable> {
  $$InvoiceSequencesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get nextValue => $composableBuilder(
      column: $table.nextValue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$InvoiceSequencesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvoiceSequencesTableTable> {
  $$InvoiceSequencesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<int> get nextValue =>
      $composableBuilder(column: $table.nextValue, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$InvoiceSequencesTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $InvoiceSequencesTableTable,
    InvoiceSequenceRow,
    $$InvoiceSequencesTableTableFilterComposer,
    $$InvoiceSequencesTableTableOrderingComposer,
    $$InvoiceSequencesTableTableAnnotationComposer,
    $$InvoiceSequencesTableTableCreateCompanionBuilder,
    $$InvoiceSequencesTableTableUpdateCompanionBuilder,
    (
      InvoiceSequenceRow,
      BaseReferences<_$AppDatabase, $InvoiceSequencesTableTable,
          InvoiceSequenceRow>
    ),
    InvoiceSequenceRow,
    PrefetchHooks Function()> {
  $$InvoiceSequencesTableTableTableManager(
      _$AppDatabase db, $InvoiceSequencesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvoiceSequencesTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$InvoiceSequencesTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvoiceSequencesTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> businessId = const Value.absent(),
            Value<int> nextValue = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              InvoiceSequencesTableCompanion(
            businessId: businessId,
            nextValue: nextValue,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String businessId,
            Value<int> nextValue = const Value.absent(),
            required int updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              InvoiceSequencesTableCompanion.insert(
            businessId: businessId,
            nextValue: nextValue,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$InvoiceSequencesTableTable,
                        InvoiceSequenceRow>(table),
                    BaseReferences<_$AppDatabase, $InvoiceSequencesTableTable,
                        InvoiceSequenceRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$InvoiceSequencesTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $InvoiceSequencesTableTable,
        InvoiceSequenceRow,
        $$InvoiceSequencesTableTableFilterComposer,
        $$InvoiceSequencesTableTableOrderingComposer,
        $$InvoiceSequencesTableTableAnnotationComposer,
        $$InvoiceSequencesTableTableCreateCompanionBuilder,
        $$InvoiceSequencesTableTableUpdateCompanionBuilder,
        (
          InvoiceSequenceRow,
          BaseReferences<_$AppDatabase, $InvoiceSequencesTableTable,
              InvoiceSequenceRow>
        ),
        InvoiceSequenceRow,
        PrefetchHooks Function()>;
typedef $$CustomersTableTableCreateCompanionBuilder = CustomersTableCompanion
    Function({
  required String id,
  required String businessId,
  required String displayName,
  Value<String?> phone,
  Value<String?> email,
  Value<String?> addressLine1,
  Value<String?> addressLine2,
  Value<String?> city,
  Value<String?> stateRegion,
  Value<String?> postalCode,
  Value<String?> countryCode,
  Value<String?> notes,
  Value<bool> isArchived,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$CustomersTableTableUpdateCompanionBuilder = CustomersTableCompanion
    Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> displayName,
  Value<String?> phone,
  Value<String?> email,
  Value<String?> addressLine1,
  Value<String?> addressLine2,
  Value<String?> city,
  Value<String?> stateRegion,
  Value<String?> postalCode,
  Value<String?> countryCode,
  Value<String?> notes,
  Value<bool> isArchived,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$CustomersTableTableFilterComposer
    extends Composer<_$AppDatabase, $CustomersTableTable> {
  $$CustomersTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get addressLine1 => $composableBuilder(
      column: $table.addressLine1, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get addressLine2 => $composableBuilder(
      column: $table.addressLine2, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stateRegion => $composableBuilder(
      column: $table.stateRegion, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get postalCode => $composableBuilder(
      column: $table.postalCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$CustomersTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomersTableTable> {
  $$CustomersTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get addressLine1 => $composableBuilder(
      column: $table.addressLine1,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get addressLine2 => $composableBuilder(
      column: $table.addressLine2,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stateRegion => $composableBuilder(
      column: $table.stateRegion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get postalCode => $composableBuilder(
      column: $table.postalCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$CustomersTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomersTableTable> {
  $$CustomersTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
      column: $table.displayName, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get addressLine1 => $composableBuilder(
      column: $table.addressLine1, builder: (column) => column);

  GeneratedColumn<String> get addressLine2 => $composableBuilder(
      column: $table.addressLine2, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get stateRegion => $composableBuilder(
      column: $table.stateRegion, builder: (column) => column);

  GeneratedColumn<String> get postalCode => $composableBuilder(
      column: $table.postalCode, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CustomersTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CustomersTableTable,
    CustomerRow,
    $$CustomersTableTableFilterComposer,
    $$CustomersTableTableOrderingComposer,
    $$CustomersTableTableAnnotationComposer,
    $$CustomersTableTableCreateCompanionBuilder,
    $$CustomersTableTableUpdateCompanionBuilder,
    (
      CustomerRow,
      BaseReferences<_$AppDatabase, $CustomersTableTable, CustomerRow>
    ),
    CustomerRow,
    PrefetchHooks Function()> {
  $$CustomersTableTableTableManager(
      _$AppDatabase db, $CustomersTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> displayName = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> addressLine1 = const Value.absent(),
            Value<String?> addressLine2 = const Value.absent(),
            Value<String?> city = const Value.absent(),
            Value<String?> stateRegion = const Value.absent(),
            Value<String?> postalCode = const Value.absent(),
            Value<String?> countryCode = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<bool> isArchived = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CustomersTableCompanion(
            id: id,
            businessId: businessId,
            displayName: displayName,
            phone: phone,
            email: email,
            addressLine1: addressLine1,
            addressLine2: addressLine2,
            city: city,
            stateRegion: stateRegion,
            postalCode: postalCode,
            countryCode: countryCode,
            notes: notes,
            isArchived: isArchived,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String displayName,
            Value<String?> phone = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> addressLine1 = const Value.absent(),
            Value<String?> addressLine2 = const Value.absent(),
            Value<String?> city = const Value.absent(),
            Value<String?> stateRegion = const Value.absent(),
            Value<String?> postalCode = const Value.absent(),
            Value<String?> countryCode = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<bool> isArchived = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              CustomersTableCompanion.insert(
            id: id,
            businessId: businessId,
            displayName: displayName,
            phone: phone,
            email: email,
            addressLine1: addressLine1,
            addressLine2: addressLine2,
            city: city,
            stateRegion: stateRegion,
            postalCode: postalCode,
            countryCode: countryCode,
            notes: notes,
            isArchived: isArchived,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CustomersTableTable, CustomerRow>(table),
                    BaseReferences<_$AppDatabase, $CustomersTableTable,
                        CustomerRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CustomersTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CustomersTableTable,
    CustomerRow,
    $$CustomersTableTableFilterComposer,
    $$CustomersTableTableOrderingComposer,
    $$CustomersTableTableAnnotationComposer,
    $$CustomersTableTableCreateCompanionBuilder,
    $$CustomersTableTableUpdateCompanionBuilder,
    (
      CustomerRow,
      BaseReferences<_$AppDatabase, $CustomersTableTable, CustomerRow>
    ),
    CustomerRow,
    PrefetchHooks Function()>;
typedef $$ProductsServicesTableTableCreateCompanionBuilder
    = ProductsServicesTableCompanion Function({
  required String id,
  required String businessId,
  required String name,
  Value<String?> description,
  Value<String> unitLabel,
  Value<int> defaultUnitPricePaise,
  Value<String> kind,
  Value<bool> isArchived,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$ProductsServicesTableTableUpdateCompanionBuilder
    = ProductsServicesTableCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> name,
  Value<String?> description,
  Value<String> unitLabel,
  Value<int> defaultUnitPricePaise,
  Value<String> kind,
  Value<bool> isArchived,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$ProductsServicesTableTableFilterComposer
    extends Composer<_$AppDatabase, $ProductsServicesTableTable> {
  $$ProductsServicesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unitLabel => $composableBuilder(
      column: $table.unitLabel, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get defaultUnitPricePaise => $composableBuilder(
      column: $table.defaultUnitPricePaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$ProductsServicesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductsServicesTableTable> {
  $$ProductsServicesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unitLabel => $composableBuilder(
      column: $table.unitLabel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get defaultUnitPricePaise => $composableBuilder(
      column: $table.defaultUnitPricePaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$ProductsServicesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductsServicesTableTable> {
  $$ProductsServicesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get unitLabel =>
      $composableBuilder(column: $table.unitLabel, builder: (column) => column);

  GeneratedColumn<int> get defaultUnitPricePaise => $composableBuilder(
      column: $table.defaultUnitPricePaise, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProductsServicesTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ProductsServicesTableTable,
    ProductServiceRow,
    $$ProductsServicesTableTableFilterComposer,
    $$ProductsServicesTableTableOrderingComposer,
    $$ProductsServicesTableTableAnnotationComposer,
    $$ProductsServicesTableTableCreateCompanionBuilder,
    $$ProductsServicesTableTableUpdateCompanionBuilder,
    (
      ProductServiceRow,
      BaseReferences<_$AppDatabase, $ProductsServicesTableTable,
          ProductServiceRow>
    ),
    ProductServiceRow,
    PrefetchHooks Function()> {
  $$ProductsServicesTableTableTableManager(
      _$AppDatabase db, $ProductsServicesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsServicesTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsServicesTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsServicesTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<String> unitLabel = const Value.absent(),
            Value<int> defaultUnitPricePaise = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<bool> isArchived = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProductsServicesTableCompanion(
            id: id,
            businessId: businessId,
            name: name,
            description: description,
            unitLabel: unitLabel,
            defaultUnitPricePaise: defaultUnitPricePaise,
            kind: kind,
            isArchived: isArchived,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String name,
            Value<String?> description = const Value.absent(),
            Value<String> unitLabel = const Value.absent(),
            Value<int> defaultUnitPricePaise = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<bool> isArchived = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              ProductsServicesTableCompanion.insert(
            id: id,
            businessId: businessId,
            name: name,
            description: description,
            unitLabel: unitLabel,
            defaultUnitPricePaise: defaultUnitPricePaise,
            kind: kind,
            isArchived: isArchived,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ProductsServicesTableTable, ProductServiceRow>(
                        table),
                    BaseReferences<_$AppDatabase, $ProductsServicesTableTable,
                        ProductServiceRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ProductsServicesTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $ProductsServicesTableTable,
        ProductServiceRow,
        $$ProductsServicesTableTableFilterComposer,
        $$ProductsServicesTableTableOrderingComposer,
        $$ProductsServicesTableTableAnnotationComposer,
        $$ProductsServicesTableTableCreateCompanionBuilder,
        $$ProductsServicesTableTableUpdateCompanionBuilder,
        (
          ProductServiceRow,
          BaseReferences<_$AppDatabase, $ProductsServicesTableTable,
              ProductServiceRow>
        ),
        ProductServiceRow,
        PrefetchHooks Function()>;
typedef $$InvoicesTableTableCreateCompanionBuilder = InvoicesTableCompanion
    Function({
  required String id,
  required String businessId,
  Value<String?> customerId,
  Value<String?> correctsInvoiceId,
  Value<String?> invoiceNumber,
  Value<int?> sequenceNumber,
  Value<String> status,
  required String invoiceDate,
  Value<String?> dueDate,
  Value<String> currencyCode,
  Value<String> sellerNameSnapshot,
  Value<String?> sellerPhoneSnapshot,
  Value<String?> sellerEmailSnapshot,
  Value<String?> sellerAddressSnapshot,
  required String customerNameSnapshot,
  Value<String?> customerPhoneSnapshot,
  Value<String?> customerEmailSnapshot,
  Value<String?> customerAddressSnapshot,
  Value<String?> termsSnapshot,
  Value<int> subtotalPaise,
  Value<int> itemDiscountTotalPaise,
  Value<String> invoiceDiscountType,
  Value<int?> invoiceDiscountInputPaise,
  Value<int?> invoiceDiscountRateBps,
  Value<int> invoiceDiscountPaise,
  Value<int> chargesTotalPaise,
  Value<int> taxTotalPaise,
  Value<int> roundingAdjustmentPaise,
  Value<int> grandTotalPaise,
  Value<String> taxMode,
  Value<String?> placeOfSupplyCode,
  Value<int?> cancelledAt,
  Value<String?> cancellationReason,
  Value<int?> issuedAt,
  Value<String?> sellerGstinSnapshot,
  Value<String?> customerGstinSnapshot,
  Value<String?> signatureImageSnapshot,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$InvoicesTableTableUpdateCompanionBuilder = InvoicesTableCompanion
    Function({
  Value<String> id,
  Value<String> businessId,
  Value<String?> customerId,
  Value<String?> correctsInvoiceId,
  Value<String?> invoiceNumber,
  Value<int?> sequenceNumber,
  Value<String> status,
  Value<String> invoiceDate,
  Value<String?> dueDate,
  Value<String> currencyCode,
  Value<String> sellerNameSnapshot,
  Value<String?> sellerPhoneSnapshot,
  Value<String?> sellerEmailSnapshot,
  Value<String?> sellerAddressSnapshot,
  Value<String> customerNameSnapshot,
  Value<String?> customerPhoneSnapshot,
  Value<String?> customerEmailSnapshot,
  Value<String?> customerAddressSnapshot,
  Value<String?> termsSnapshot,
  Value<int> subtotalPaise,
  Value<int> itemDiscountTotalPaise,
  Value<String> invoiceDiscountType,
  Value<int?> invoiceDiscountInputPaise,
  Value<int?> invoiceDiscountRateBps,
  Value<int> invoiceDiscountPaise,
  Value<int> chargesTotalPaise,
  Value<int> taxTotalPaise,
  Value<int> roundingAdjustmentPaise,
  Value<int> grandTotalPaise,
  Value<String> taxMode,
  Value<String?> placeOfSupplyCode,
  Value<int?> cancelledAt,
  Value<String?> cancellationReason,
  Value<int?> issuedAt,
  Value<String?> sellerGstinSnapshot,
  Value<String?> customerGstinSnapshot,
  Value<String?> signatureImageSnapshot,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$InvoicesTableTableReferences
    extends BaseReferences<_$AppDatabase, $InvoicesTableTable, InvoiceRow> {
  $$InvoicesTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $InvoicesTableTable _correctsInvoiceIdTable(_$AppDatabase db) =>
      db.invoicesTable
          .createAlias('invoices__corrects_invoice_id__invoices__id');

  $$InvoicesTableTableProcessedTableManager? get correctsInvoiceId {
    final $_column = $_itemColumn<String>('corrects_invoice_id');
    if ($_column == null) return null;
    final manager = $$InvoicesTableTableTableManager($_db, $_db.invoicesTable)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_correctsInvoiceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$InvoicesTableTableFilterComposer
    extends Composer<_$AppDatabase, $InvoicesTableTable> {
  $$InvoicesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get invoiceNumber => $composableBuilder(
      column: $table.invoiceNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sequenceNumber => $composableBuilder(
      column: $table.sequenceNumber,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get invoiceDate => $composableBuilder(
      column: $table.invoiceDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sellerNameSnapshot => $composableBuilder(
      column: $table.sellerNameSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sellerPhoneSnapshot => $composableBuilder(
      column: $table.sellerPhoneSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sellerEmailSnapshot => $composableBuilder(
      column: $table.sellerEmailSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sellerAddressSnapshot => $composableBuilder(
      column: $table.sellerAddressSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerNameSnapshot => $composableBuilder(
      column: $table.customerNameSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerPhoneSnapshot => $composableBuilder(
      column: $table.customerPhoneSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerEmailSnapshot => $composableBuilder(
      column: $table.customerEmailSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerAddressSnapshot => $composableBuilder(
      column: $table.customerAddressSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get termsSnapshot => $composableBuilder(
      column: $table.termsSnapshot, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get subtotalPaise => $composableBuilder(
      column: $table.subtotalPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get itemDiscountTotalPaise => $composableBuilder(
      column: $table.itemDiscountTotalPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get invoiceDiscountType => $composableBuilder(
      column: $table.invoiceDiscountType,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get invoiceDiscountInputPaise => $composableBuilder(
      column: $table.invoiceDiscountInputPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get invoiceDiscountRateBps => $composableBuilder(
      column: $table.invoiceDiscountRateBps,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get invoiceDiscountPaise => $composableBuilder(
      column: $table.invoiceDiscountPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chargesTotalPaise => $composableBuilder(
      column: $table.chargesTotalPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get taxTotalPaise => $composableBuilder(
      column: $table.taxTotalPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get roundingAdjustmentPaise => $composableBuilder(
      column: $table.roundingAdjustmentPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get grandTotalPaise => $composableBuilder(
      column: $table.grandTotalPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxMode => $composableBuilder(
      column: $table.taxMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get placeOfSupplyCode => $composableBuilder(
      column: $table.placeOfSupplyCode,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cancelledAt => $composableBuilder(
      column: $table.cancelledAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cancellationReason => $composableBuilder(
      column: $table.cancellationReason,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get issuedAt => $composableBuilder(
      column: $table.issuedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sellerGstinSnapshot => $composableBuilder(
      column: $table.sellerGstinSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerGstinSnapshot => $composableBuilder(
      column: $table.customerGstinSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get signatureImageSnapshot => $composableBuilder(
      column: $table.signatureImageSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$InvoicesTableTableFilterComposer get correctsInvoiceId {
    final $$InvoicesTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.correctsInvoiceId,
        referencedTable: $db.invoicesTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InvoicesTableTableFilterComposer(
              $db: $db,
              $table: $db.invoicesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$InvoicesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $InvoicesTableTable> {
  $$InvoicesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get invoiceNumber => $composableBuilder(
      column: $table.invoiceNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sequenceNumber => $composableBuilder(
      column: $table.sequenceNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get invoiceDate => $composableBuilder(
      column: $table.invoiceDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sellerNameSnapshot => $composableBuilder(
      column: $table.sellerNameSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sellerPhoneSnapshot => $composableBuilder(
      column: $table.sellerPhoneSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sellerEmailSnapshot => $composableBuilder(
      column: $table.sellerEmailSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sellerAddressSnapshot => $composableBuilder(
      column: $table.sellerAddressSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerNameSnapshot => $composableBuilder(
      column: $table.customerNameSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerPhoneSnapshot => $composableBuilder(
      column: $table.customerPhoneSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerEmailSnapshot => $composableBuilder(
      column: $table.customerEmailSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerAddressSnapshot => $composableBuilder(
      column: $table.customerAddressSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get termsSnapshot => $composableBuilder(
      column: $table.termsSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get subtotalPaise => $composableBuilder(
      column: $table.subtotalPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get itemDiscountTotalPaise => $composableBuilder(
      column: $table.itemDiscountTotalPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get invoiceDiscountType => $composableBuilder(
      column: $table.invoiceDiscountType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get invoiceDiscountInputPaise => $composableBuilder(
      column: $table.invoiceDiscountInputPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get invoiceDiscountRateBps => $composableBuilder(
      column: $table.invoiceDiscountRateBps,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get invoiceDiscountPaise => $composableBuilder(
      column: $table.invoiceDiscountPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chargesTotalPaise => $composableBuilder(
      column: $table.chargesTotalPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get taxTotalPaise => $composableBuilder(
      column: $table.taxTotalPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get roundingAdjustmentPaise => $composableBuilder(
      column: $table.roundingAdjustmentPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get grandTotalPaise => $composableBuilder(
      column: $table.grandTotalPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxMode => $composableBuilder(
      column: $table.taxMode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get placeOfSupplyCode => $composableBuilder(
      column: $table.placeOfSupplyCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cancelledAt => $composableBuilder(
      column: $table.cancelledAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cancellationReason => $composableBuilder(
      column: $table.cancellationReason,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get issuedAt => $composableBuilder(
      column: $table.issuedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sellerGstinSnapshot => $composableBuilder(
      column: $table.sellerGstinSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerGstinSnapshot => $composableBuilder(
      column: $table.customerGstinSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get signatureImageSnapshot => $composableBuilder(
      column: $table.signatureImageSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$InvoicesTableTableOrderingComposer get correctsInvoiceId {
    final $$InvoicesTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.correctsInvoiceId,
        referencedTable: $db.invoicesTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InvoicesTableTableOrderingComposer(
              $db: $db,
              $table: $db.invoicesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$InvoicesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvoicesTableTable> {
  $$InvoicesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => column);

  GeneratedColumn<String> get invoiceNumber => $composableBuilder(
      column: $table.invoiceNumber, builder: (column) => column);

  GeneratedColumn<int> get sequenceNumber => $composableBuilder(
      column: $table.sequenceNumber, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get invoiceDate => $composableBuilder(
      column: $table.invoiceDate, builder: (column) => column);

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode, builder: (column) => column);

  GeneratedColumn<String> get sellerNameSnapshot => $composableBuilder(
      column: $table.sellerNameSnapshot, builder: (column) => column);

  GeneratedColumn<String> get sellerPhoneSnapshot => $composableBuilder(
      column: $table.sellerPhoneSnapshot, builder: (column) => column);

  GeneratedColumn<String> get sellerEmailSnapshot => $composableBuilder(
      column: $table.sellerEmailSnapshot, builder: (column) => column);

  GeneratedColumn<String> get sellerAddressSnapshot => $composableBuilder(
      column: $table.sellerAddressSnapshot, builder: (column) => column);

  GeneratedColumn<String> get customerNameSnapshot => $composableBuilder(
      column: $table.customerNameSnapshot, builder: (column) => column);

  GeneratedColumn<String> get customerPhoneSnapshot => $composableBuilder(
      column: $table.customerPhoneSnapshot, builder: (column) => column);

  GeneratedColumn<String> get customerEmailSnapshot => $composableBuilder(
      column: $table.customerEmailSnapshot, builder: (column) => column);

  GeneratedColumn<String> get customerAddressSnapshot => $composableBuilder(
      column: $table.customerAddressSnapshot, builder: (column) => column);

  GeneratedColumn<String> get termsSnapshot => $composableBuilder(
      column: $table.termsSnapshot, builder: (column) => column);

  GeneratedColumn<int> get subtotalPaise => $composableBuilder(
      column: $table.subtotalPaise, builder: (column) => column);

  GeneratedColumn<int> get itemDiscountTotalPaise => $composableBuilder(
      column: $table.itemDiscountTotalPaise, builder: (column) => column);

  GeneratedColumn<String> get invoiceDiscountType => $composableBuilder(
      column: $table.invoiceDiscountType, builder: (column) => column);

  GeneratedColumn<int> get invoiceDiscountInputPaise => $composableBuilder(
      column: $table.invoiceDiscountInputPaise, builder: (column) => column);

  GeneratedColumn<int> get invoiceDiscountRateBps => $composableBuilder(
      column: $table.invoiceDiscountRateBps, builder: (column) => column);

  GeneratedColumn<int> get invoiceDiscountPaise => $composableBuilder(
      column: $table.invoiceDiscountPaise, builder: (column) => column);

  GeneratedColumn<int> get chargesTotalPaise => $composableBuilder(
      column: $table.chargesTotalPaise, builder: (column) => column);

  GeneratedColumn<int> get taxTotalPaise => $composableBuilder(
      column: $table.taxTotalPaise, builder: (column) => column);

  GeneratedColumn<int> get roundingAdjustmentPaise => $composableBuilder(
      column: $table.roundingAdjustmentPaise, builder: (column) => column);

  GeneratedColumn<int> get grandTotalPaise => $composableBuilder(
      column: $table.grandTotalPaise, builder: (column) => column);

  GeneratedColumn<String> get taxMode =>
      $composableBuilder(column: $table.taxMode, builder: (column) => column);

  GeneratedColumn<String> get placeOfSupplyCode => $composableBuilder(
      column: $table.placeOfSupplyCode, builder: (column) => column);

  GeneratedColumn<int> get cancelledAt => $composableBuilder(
      column: $table.cancelledAt, builder: (column) => column);

  GeneratedColumn<String> get cancellationReason => $composableBuilder(
      column: $table.cancellationReason, builder: (column) => column);

  GeneratedColumn<int> get issuedAt =>
      $composableBuilder(column: $table.issuedAt, builder: (column) => column);

  GeneratedColumn<String> get sellerGstinSnapshot => $composableBuilder(
      column: $table.sellerGstinSnapshot, builder: (column) => column);

  GeneratedColumn<String> get customerGstinSnapshot => $composableBuilder(
      column: $table.customerGstinSnapshot, builder: (column) => column);

  GeneratedColumn<String> get signatureImageSnapshot => $composableBuilder(
      column: $table.signatureImageSnapshot, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$InvoicesTableTableAnnotationComposer get correctsInvoiceId {
    final $$InvoicesTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.correctsInvoiceId,
        referencedTable: $db.invoicesTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InvoicesTableTableAnnotationComposer(
              $db: $db,
              $table: $db.invoicesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$InvoicesTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $InvoicesTableTable,
    InvoiceRow,
    $$InvoicesTableTableFilterComposer,
    $$InvoicesTableTableOrderingComposer,
    $$InvoicesTableTableAnnotationComposer,
    $$InvoicesTableTableCreateCompanionBuilder,
    $$InvoicesTableTableUpdateCompanionBuilder,
    (InvoiceRow, $$InvoicesTableTableReferences),
    InvoiceRow,
    PrefetchHooks Function({bool correctsInvoiceId})> {
  $$InvoicesTableTableTableManager(_$AppDatabase db, $InvoicesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvoicesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvoicesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvoicesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String?> customerId = const Value.absent(),
            Value<String?> correctsInvoiceId = const Value.absent(),
            Value<String?> invoiceNumber = const Value.absent(),
            Value<int?> sequenceNumber = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> invoiceDate = const Value.absent(),
            Value<String?> dueDate = const Value.absent(),
            Value<String> currencyCode = const Value.absent(),
            Value<String> sellerNameSnapshot = const Value.absent(),
            Value<String?> sellerPhoneSnapshot = const Value.absent(),
            Value<String?> sellerEmailSnapshot = const Value.absent(),
            Value<String?> sellerAddressSnapshot = const Value.absent(),
            Value<String> customerNameSnapshot = const Value.absent(),
            Value<String?> customerPhoneSnapshot = const Value.absent(),
            Value<String?> customerEmailSnapshot = const Value.absent(),
            Value<String?> customerAddressSnapshot = const Value.absent(),
            Value<String?> termsSnapshot = const Value.absent(),
            Value<int> subtotalPaise = const Value.absent(),
            Value<int> itemDiscountTotalPaise = const Value.absent(),
            Value<String> invoiceDiscountType = const Value.absent(),
            Value<int?> invoiceDiscountInputPaise = const Value.absent(),
            Value<int?> invoiceDiscountRateBps = const Value.absent(),
            Value<int> invoiceDiscountPaise = const Value.absent(),
            Value<int> chargesTotalPaise = const Value.absent(),
            Value<int> taxTotalPaise = const Value.absent(),
            Value<int> roundingAdjustmentPaise = const Value.absent(),
            Value<int> grandTotalPaise = const Value.absent(),
            Value<String> taxMode = const Value.absent(),
            Value<String?> placeOfSupplyCode = const Value.absent(),
            Value<int?> cancelledAt = const Value.absent(),
            Value<String?> cancellationReason = const Value.absent(),
            Value<int?> issuedAt = const Value.absent(),
            Value<String?> sellerGstinSnapshot = const Value.absent(),
            Value<String?> customerGstinSnapshot = const Value.absent(),
            Value<String?> signatureImageSnapshot = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              InvoicesTableCompanion(
            id: id,
            businessId: businessId,
            customerId: customerId,
            correctsInvoiceId: correctsInvoiceId,
            invoiceNumber: invoiceNumber,
            sequenceNumber: sequenceNumber,
            status: status,
            invoiceDate: invoiceDate,
            dueDate: dueDate,
            currencyCode: currencyCode,
            sellerNameSnapshot: sellerNameSnapshot,
            sellerPhoneSnapshot: sellerPhoneSnapshot,
            sellerEmailSnapshot: sellerEmailSnapshot,
            sellerAddressSnapshot: sellerAddressSnapshot,
            customerNameSnapshot: customerNameSnapshot,
            customerPhoneSnapshot: customerPhoneSnapshot,
            customerEmailSnapshot: customerEmailSnapshot,
            customerAddressSnapshot: customerAddressSnapshot,
            termsSnapshot: termsSnapshot,
            subtotalPaise: subtotalPaise,
            itemDiscountTotalPaise: itemDiscountTotalPaise,
            invoiceDiscountType: invoiceDiscountType,
            invoiceDiscountInputPaise: invoiceDiscountInputPaise,
            invoiceDiscountRateBps: invoiceDiscountRateBps,
            invoiceDiscountPaise: invoiceDiscountPaise,
            chargesTotalPaise: chargesTotalPaise,
            taxTotalPaise: taxTotalPaise,
            roundingAdjustmentPaise: roundingAdjustmentPaise,
            grandTotalPaise: grandTotalPaise,
            taxMode: taxMode,
            placeOfSupplyCode: placeOfSupplyCode,
            cancelledAt: cancelledAt,
            cancellationReason: cancellationReason,
            issuedAt: issuedAt,
            sellerGstinSnapshot: sellerGstinSnapshot,
            customerGstinSnapshot: customerGstinSnapshot,
            signatureImageSnapshot: signatureImageSnapshot,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            Value<String?> customerId = const Value.absent(),
            Value<String?> correctsInvoiceId = const Value.absent(),
            Value<String?> invoiceNumber = const Value.absent(),
            Value<int?> sequenceNumber = const Value.absent(),
            Value<String> status = const Value.absent(),
            required String invoiceDate,
            Value<String?> dueDate = const Value.absent(),
            Value<String> currencyCode = const Value.absent(),
            Value<String> sellerNameSnapshot = const Value.absent(),
            Value<String?> sellerPhoneSnapshot = const Value.absent(),
            Value<String?> sellerEmailSnapshot = const Value.absent(),
            Value<String?> sellerAddressSnapshot = const Value.absent(),
            required String customerNameSnapshot,
            Value<String?> customerPhoneSnapshot = const Value.absent(),
            Value<String?> customerEmailSnapshot = const Value.absent(),
            Value<String?> customerAddressSnapshot = const Value.absent(),
            Value<String?> termsSnapshot = const Value.absent(),
            Value<int> subtotalPaise = const Value.absent(),
            Value<int> itemDiscountTotalPaise = const Value.absent(),
            Value<String> invoiceDiscountType = const Value.absent(),
            Value<int?> invoiceDiscountInputPaise = const Value.absent(),
            Value<int?> invoiceDiscountRateBps = const Value.absent(),
            Value<int> invoiceDiscountPaise = const Value.absent(),
            Value<int> chargesTotalPaise = const Value.absent(),
            Value<int> taxTotalPaise = const Value.absent(),
            Value<int> roundingAdjustmentPaise = const Value.absent(),
            Value<int> grandTotalPaise = const Value.absent(),
            Value<String> taxMode = const Value.absent(),
            Value<String?> placeOfSupplyCode = const Value.absent(),
            Value<int?> cancelledAt = const Value.absent(),
            Value<String?> cancellationReason = const Value.absent(),
            Value<int?> issuedAt = const Value.absent(),
            Value<String?> sellerGstinSnapshot = const Value.absent(),
            Value<String?> customerGstinSnapshot = const Value.absent(),
            Value<String?> signatureImageSnapshot = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              InvoicesTableCompanion.insert(
            id: id,
            businessId: businessId,
            customerId: customerId,
            correctsInvoiceId: correctsInvoiceId,
            invoiceNumber: invoiceNumber,
            sequenceNumber: sequenceNumber,
            status: status,
            invoiceDate: invoiceDate,
            dueDate: dueDate,
            currencyCode: currencyCode,
            sellerNameSnapshot: sellerNameSnapshot,
            sellerPhoneSnapshot: sellerPhoneSnapshot,
            sellerEmailSnapshot: sellerEmailSnapshot,
            sellerAddressSnapshot: sellerAddressSnapshot,
            customerNameSnapshot: customerNameSnapshot,
            customerPhoneSnapshot: customerPhoneSnapshot,
            customerEmailSnapshot: customerEmailSnapshot,
            customerAddressSnapshot: customerAddressSnapshot,
            termsSnapshot: termsSnapshot,
            subtotalPaise: subtotalPaise,
            itemDiscountTotalPaise: itemDiscountTotalPaise,
            invoiceDiscountType: invoiceDiscountType,
            invoiceDiscountInputPaise: invoiceDiscountInputPaise,
            invoiceDiscountRateBps: invoiceDiscountRateBps,
            invoiceDiscountPaise: invoiceDiscountPaise,
            chargesTotalPaise: chargesTotalPaise,
            taxTotalPaise: taxTotalPaise,
            roundingAdjustmentPaise: roundingAdjustmentPaise,
            grandTotalPaise: grandTotalPaise,
            taxMode: taxMode,
            placeOfSupplyCode: placeOfSupplyCode,
            cancelledAt: cancelledAt,
            cancellationReason: cancellationReason,
            issuedAt: issuedAt,
            sellerGstinSnapshot: sellerGstinSnapshot,
            customerGstinSnapshot: customerGstinSnapshot,
            signatureImageSnapshot: signatureImageSnapshot,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$InvoicesTableTable, InvoiceRow>(table),
                    $$InvoicesTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({correctsInvoiceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (correctsInvoiceId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.correctsInvoiceId,
                    referencedTable: $$InvoicesTableTableReferences
                        ._correctsInvoiceIdTable(db),
                    referencedColumn: $$InvoicesTableTableReferences
                        ._correctsInvoiceIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$InvoicesTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $InvoicesTableTable,
    InvoiceRow,
    $$InvoicesTableTableFilterComposer,
    $$InvoicesTableTableOrderingComposer,
    $$InvoicesTableTableAnnotationComposer,
    $$InvoicesTableTableCreateCompanionBuilder,
    $$InvoicesTableTableUpdateCompanionBuilder,
    (InvoiceRow, $$InvoicesTableTableReferences),
    InvoiceRow,
    PrefetchHooks Function({bool correctsInvoiceId})>;
typedef $$InvoiceItemsTableTableCreateCompanionBuilder
    = InvoiceItemsTableCompanion Function({
  required String id,
  required String invoiceId,
  Value<String?> productServiceId,
  required int lineOrder,
  required String nameSnapshot,
  Value<String?> descriptionSnapshot,
  Value<String> unitLabelSnapshot,
  required int quantityMilli,
  required int unitPricePaise,
  Value<int> grossAmountPaise,
  Value<String> discountType,
  Value<int?> discountInputPaise,
  Value<int?> discountRateBps,
  Value<int> discountPaise,
  Value<int> netBeforeInvoiceDiscountPaise,
  Value<int> invoiceDiscountSharePaise,
  Value<int> taxableAmountPaise,
  Value<String?> hsnSac,
  Value<int> gstRateBps,
  Value<int> taxAmountPaise,
  Value<int> lineTotalPaise,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$InvoiceItemsTableTableUpdateCompanionBuilder
    = InvoiceItemsTableCompanion Function({
  Value<String> id,
  Value<String> invoiceId,
  Value<String?> productServiceId,
  Value<int> lineOrder,
  Value<String> nameSnapshot,
  Value<String?> descriptionSnapshot,
  Value<String> unitLabelSnapshot,
  Value<int> quantityMilli,
  Value<int> unitPricePaise,
  Value<int> grossAmountPaise,
  Value<String> discountType,
  Value<int?> discountInputPaise,
  Value<int?> discountRateBps,
  Value<int> discountPaise,
  Value<int> netBeforeInvoiceDiscountPaise,
  Value<int> invoiceDiscountSharePaise,
  Value<int> taxableAmountPaise,
  Value<String?> hsnSac,
  Value<int> gstRateBps,
  Value<int> taxAmountPaise,
  Value<int> lineTotalPaise,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$InvoiceItemsTableTableFilterComposer
    extends Composer<_$AppDatabase, $InvoiceItemsTableTable> {
  $$InvoiceItemsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get invoiceId => $composableBuilder(
      column: $table.invoiceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get productServiceId => $composableBuilder(
      column: $table.productServiceId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lineOrder => $composableBuilder(
      column: $table.lineOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nameSnapshot => $composableBuilder(
      column: $table.nameSnapshot, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get descriptionSnapshot => $composableBuilder(
      column: $table.descriptionSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unitLabelSnapshot => $composableBuilder(
      column: $table.unitLabelSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quantityMilli => $composableBuilder(
      column: $table.quantityMilli, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get unitPricePaise => $composableBuilder(
      column: $table.unitPricePaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get grossAmountPaise => $composableBuilder(
      column: $table.grossAmountPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get discountType => $composableBuilder(
      column: $table.discountType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get discountInputPaise => $composableBuilder(
      column: $table.discountInputPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get discountRateBps => $composableBuilder(
      column: $table.discountRateBps,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get discountPaise => $composableBuilder(
      column: $table.discountPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get netBeforeInvoiceDiscountPaise => $composableBuilder(
      column: $table.netBeforeInvoiceDiscountPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get invoiceDiscountSharePaise => $composableBuilder(
      column: $table.invoiceDiscountSharePaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get taxableAmountPaise => $composableBuilder(
      column: $table.taxableAmountPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hsnSac => $composableBuilder(
      column: $table.hsnSac, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get gstRateBps => $composableBuilder(
      column: $table.gstRateBps, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get taxAmountPaise => $composableBuilder(
      column: $table.taxAmountPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lineTotalPaise => $composableBuilder(
      column: $table.lineTotalPaise,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$InvoiceItemsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $InvoiceItemsTableTable> {
  $$InvoiceItemsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get invoiceId => $composableBuilder(
      column: $table.invoiceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get productServiceId => $composableBuilder(
      column: $table.productServiceId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lineOrder => $composableBuilder(
      column: $table.lineOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nameSnapshot => $composableBuilder(
      column: $table.nameSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get descriptionSnapshot => $composableBuilder(
      column: $table.descriptionSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unitLabelSnapshot => $composableBuilder(
      column: $table.unitLabelSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quantityMilli => $composableBuilder(
      column: $table.quantityMilli,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get unitPricePaise => $composableBuilder(
      column: $table.unitPricePaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get grossAmountPaise => $composableBuilder(
      column: $table.grossAmountPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get discountType => $composableBuilder(
      column: $table.discountType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get discountInputPaise => $composableBuilder(
      column: $table.discountInputPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get discountRateBps => $composableBuilder(
      column: $table.discountRateBps,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get discountPaise => $composableBuilder(
      column: $table.discountPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get netBeforeInvoiceDiscountPaise => $composableBuilder(
      column: $table.netBeforeInvoiceDiscountPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get invoiceDiscountSharePaise => $composableBuilder(
      column: $table.invoiceDiscountSharePaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get taxableAmountPaise => $composableBuilder(
      column: $table.taxableAmountPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hsnSac => $composableBuilder(
      column: $table.hsnSac, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get gstRateBps => $composableBuilder(
      column: $table.gstRateBps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get taxAmountPaise => $composableBuilder(
      column: $table.taxAmountPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lineTotalPaise => $composableBuilder(
      column: $table.lineTotalPaise,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$InvoiceItemsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvoiceItemsTableTable> {
  $$InvoiceItemsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get invoiceId =>
      $composableBuilder(column: $table.invoiceId, builder: (column) => column);

  GeneratedColumn<String> get productServiceId => $composableBuilder(
      column: $table.productServiceId, builder: (column) => column);

  GeneratedColumn<int> get lineOrder =>
      $composableBuilder(column: $table.lineOrder, builder: (column) => column);

  GeneratedColumn<String> get nameSnapshot => $composableBuilder(
      column: $table.nameSnapshot, builder: (column) => column);

  GeneratedColumn<String> get descriptionSnapshot => $composableBuilder(
      column: $table.descriptionSnapshot, builder: (column) => column);

  GeneratedColumn<String> get unitLabelSnapshot => $composableBuilder(
      column: $table.unitLabelSnapshot, builder: (column) => column);

  GeneratedColumn<int> get quantityMilli => $composableBuilder(
      column: $table.quantityMilli, builder: (column) => column);

  GeneratedColumn<int> get unitPricePaise => $composableBuilder(
      column: $table.unitPricePaise, builder: (column) => column);

  GeneratedColumn<int> get grossAmountPaise => $composableBuilder(
      column: $table.grossAmountPaise, builder: (column) => column);

  GeneratedColumn<String> get discountType => $composableBuilder(
      column: $table.discountType, builder: (column) => column);

  GeneratedColumn<int> get discountInputPaise => $composableBuilder(
      column: $table.discountInputPaise, builder: (column) => column);

  GeneratedColumn<int> get discountRateBps => $composableBuilder(
      column: $table.discountRateBps, builder: (column) => column);

  GeneratedColumn<int> get discountPaise => $composableBuilder(
      column: $table.discountPaise, builder: (column) => column);

  GeneratedColumn<int> get netBeforeInvoiceDiscountPaise => $composableBuilder(
      column: $table.netBeforeInvoiceDiscountPaise,
      builder: (column) => column);

  GeneratedColumn<int> get invoiceDiscountSharePaise => $composableBuilder(
      column: $table.invoiceDiscountSharePaise, builder: (column) => column);

  GeneratedColumn<int> get taxableAmountPaise => $composableBuilder(
      column: $table.taxableAmountPaise, builder: (column) => column);

  GeneratedColumn<String> get hsnSac =>
      $composableBuilder(column: $table.hsnSac, builder: (column) => column);

  GeneratedColumn<int> get gstRateBps => $composableBuilder(
      column: $table.gstRateBps, builder: (column) => column);

  GeneratedColumn<int> get taxAmountPaise => $composableBuilder(
      column: $table.taxAmountPaise, builder: (column) => column);

  GeneratedColumn<int> get lineTotalPaise => $composableBuilder(
      column: $table.lineTotalPaise, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$InvoiceItemsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $InvoiceItemsTableTable,
    InvoiceItemRow,
    $$InvoiceItemsTableTableFilterComposer,
    $$InvoiceItemsTableTableOrderingComposer,
    $$InvoiceItemsTableTableAnnotationComposer,
    $$InvoiceItemsTableTableCreateCompanionBuilder,
    $$InvoiceItemsTableTableUpdateCompanionBuilder,
    (
      InvoiceItemRow,
      BaseReferences<_$AppDatabase, $InvoiceItemsTableTable, InvoiceItemRow>
    ),
    InvoiceItemRow,
    PrefetchHooks Function()> {
  $$InvoiceItemsTableTableTableManager(
      _$AppDatabase db, $InvoiceItemsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvoiceItemsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvoiceItemsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvoiceItemsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> invoiceId = const Value.absent(),
            Value<String?> productServiceId = const Value.absent(),
            Value<int> lineOrder = const Value.absent(),
            Value<String> nameSnapshot = const Value.absent(),
            Value<String?> descriptionSnapshot = const Value.absent(),
            Value<String> unitLabelSnapshot = const Value.absent(),
            Value<int> quantityMilli = const Value.absent(),
            Value<int> unitPricePaise = const Value.absent(),
            Value<int> grossAmountPaise = const Value.absent(),
            Value<String> discountType = const Value.absent(),
            Value<int?> discountInputPaise = const Value.absent(),
            Value<int?> discountRateBps = const Value.absent(),
            Value<int> discountPaise = const Value.absent(),
            Value<int> netBeforeInvoiceDiscountPaise = const Value.absent(),
            Value<int> invoiceDiscountSharePaise = const Value.absent(),
            Value<int> taxableAmountPaise = const Value.absent(),
            Value<String?> hsnSac = const Value.absent(),
            Value<int> gstRateBps = const Value.absent(),
            Value<int> taxAmountPaise = const Value.absent(),
            Value<int> lineTotalPaise = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              InvoiceItemsTableCompanion(
            id: id,
            invoiceId: invoiceId,
            productServiceId: productServiceId,
            lineOrder: lineOrder,
            nameSnapshot: nameSnapshot,
            descriptionSnapshot: descriptionSnapshot,
            unitLabelSnapshot: unitLabelSnapshot,
            quantityMilli: quantityMilli,
            unitPricePaise: unitPricePaise,
            grossAmountPaise: grossAmountPaise,
            discountType: discountType,
            discountInputPaise: discountInputPaise,
            discountRateBps: discountRateBps,
            discountPaise: discountPaise,
            netBeforeInvoiceDiscountPaise: netBeforeInvoiceDiscountPaise,
            invoiceDiscountSharePaise: invoiceDiscountSharePaise,
            taxableAmountPaise: taxableAmountPaise,
            hsnSac: hsnSac,
            gstRateBps: gstRateBps,
            taxAmountPaise: taxAmountPaise,
            lineTotalPaise: lineTotalPaise,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String invoiceId,
            Value<String?> productServiceId = const Value.absent(),
            required int lineOrder,
            required String nameSnapshot,
            Value<String?> descriptionSnapshot = const Value.absent(),
            Value<String> unitLabelSnapshot = const Value.absent(),
            required int quantityMilli,
            required int unitPricePaise,
            Value<int> grossAmountPaise = const Value.absent(),
            Value<String> discountType = const Value.absent(),
            Value<int?> discountInputPaise = const Value.absent(),
            Value<int?> discountRateBps = const Value.absent(),
            Value<int> discountPaise = const Value.absent(),
            Value<int> netBeforeInvoiceDiscountPaise = const Value.absent(),
            Value<int> invoiceDiscountSharePaise = const Value.absent(),
            Value<int> taxableAmountPaise = const Value.absent(),
            Value<String?> hsnSac = const Value.absent(),
            Value<int> gstRateBps = const Value.absent(),
            Value<int> taxAmountPaise = const Value.absent(),
            Value<int> lineTotalPaise = const Value.absent(),
            required int createdAt,
            required int updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              InvoiceItemsTableCompanion.insert(
            id: id,
            invoiceId: invoiceId,
            productServiceId: productServiceId,
            lineOrder: lineOrder,
            nameSnapshot: nameSnapshot,
            descriptionSnapshot: descriptionSnapshot,
            unitLabelSnapshot: unitLabelSnapshot,
            quantityMilli: quantityMilli,
            unitPricePaise: unitPricePaise,
            grossAmountPaise: grossAmountPaise,
            discountType: discountType,
            discountInputPaise: discountInputPaise,
            discountRateBps: discountRateBps,
            discountPaise: discountPaise,
            netBeforeInvoiceDiscountPaise: netBeforeInvoiceDiscountPaise,
            invoiceDiscountSharePaise: invoiceDiscountSharePaise,
            taxableAmountPaise: taxableAmountPaise,
            hsnSac: hsnSac,
            gstRateBps: gstRateBps,
            taxAmountPaise: taxAmountPaise,
            lineTotalPaise: lineTotalPaise,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$InvoiceItemsTableTable, InvoiceItemRow>(table),
                    BaseReferences<_$AppDatabase, $InvoiceItemsTableTable,
                        InvoiceItemRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$InvoiceItemsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $InvoiceItemsTableTable,
    InvoiceItemRow,
    $$InvoiceItemsTableTableFilterComposer,
    $$InvoiceItemsTableTableOrderingComposer,
    $$InvoiceItemsTableTableAnnotationComposer,
    $$InvoiceItemsTableTableCreateCompanionBuilder,
    $$InvoiceItemsTableTableUpdateCompanionBuilder,
    (
      InvoiceItemRow,
      BaseReferences<_$AppDatabase, $InvoiceItemsTableTable, InvoiceItemRow>
    ),
    InvoiceItemRow,
    PrefetchHooks Function()>;
typedef $$InvoiceAdjustmentsTableTableCreateCompanionBuilder
    = InvoiceAdjustmentsTableCompanion Function({
  required String id,
  required String invoiceId,
  Value<String> kind,
  required String labelSnapshot,
  required int amountPaise,
  Value<bool> taxableFlag,
  required int createdAt,
  Value<int> rowid,
});
typedef $$InvoiceAdjustmentsTableTableUpdateCompanionBuilder
    = InvoiceAdjustmentsTableCompanion Function({
  Value<String> id,
  Value<String> invoiceId,
  Value<String> kind,
  Value<String> labelSnapshot,
  Value<int> amountPaise,
  Value<bool> taxableFlag,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$InvoiceAdjustmentsTableTableFilterComposer
    extends Composer<_$AppDatabase, $InvoiceAdjustmentsTableTable> {
  $$InvoiceAdjustmentsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get invoiceId => $composableBuilder(
      column: $table.invoiceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get labelSnapshot => $composableBuilder(
      column: $table.labelSnapshot, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountPaise => $composableBuilder(
      column: $table.amountPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get taxableFlag => $composableBuilder(
      column: $table.taxableFlag, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$InvoiceAdjustmentsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $InvoiceAdjustmentsTableTable> {
  $$InvoiceAdjustmentsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get invoiceId => $composableBuilder(
      column: $table.invoiceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get labelSnapshot => $composableBuilder(
      column: $table.labelSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountPaise => $composableBuilder(
      column: $table.amountPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get taxableFlag => $composableBuilder(
      column: $table.taxableFlag, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$InvoiceAdjustmentsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvoiceAdjustmentsTableTable> {
  $$InvoiceAdjustmentsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get invoiceId =>
      $composableBuilder(column: $table.invoiceId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get labelSnapshot => $composableBuilder(
      column: $table.labelSnapshot, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
      column: $table.amountPaise, builder: (column) => column);

  GeneratedColumn<bool> get taxableFlag => $composableBuilder(
      column: $table.taxableFlag, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$InvoiceAdjustmentsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $InvoiceAdjustmentsTableTable,
    InvoiceAdjustmentRow,
    $$InvoiceAdjustmentsTableTableFilterComposer,
    $$InvoiceAdjustmentsTableTableOrderingComposer,
    $$InvoiceAdjustmentsTableTableAnnotationComposer,
    $$InvoiceAdjustmentsTableTableCreateCompanionBuilder,
    $$InvoiceAdjustmentsTableTableUpdateCompanionBuilder,
    (
      InvoiceAdjustmentRow,
      BaseReferences<_$AppDatabase, $InvoiceAdjustmentsTableTable,
          InvoiceAdjustmentRow>
    ),
    InvoiceAdjustmentRow,
    PrefetchHooks Function()> {
  $$InvoiceAdjustmentsTableTableTableManager(
      _$AppDatabase db, $InvoiceAdjustmentsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvoiceAdjustmentsTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$InvoiceAdjustmentsTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvoiceAdjustmentsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> invoiceId = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String> labelSnapshot = const Value.absent(),
            Value<int> amountPaise = const Value.absent(),
            Value<bool> taxableFlag = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              InvoiceAdjustmentsTableCompanion(
            id: id,
            invoiceId: invoiceId,
            kind: kind,
            labelSnapshot: labelSnapshot,
            amountPaise: amountPaise,
            taxableFlag: taxableFlag,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String invoiceId,
            Value<String> kind = const Value.absent(),
            required String labelSnapshot,
            required int amountPaise,
            Value<bool> taxableFlag = const Value.absent(),
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              InvoiceAdjustmentsTableCompanion.insert(
            id: id,
            invoiceId: invoiceId,
            kind: kind,
            labelSnapshot: labelSnapshot,
            amountPaise: amountPaise,
            taxableFlag: taxableFlag,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$InvoiceAdjustmentsTableTable,
                        InvoiceAdjustmentRow>(table),
                    BaseReferences<_$AppDatabase, $InvoiceAdjustmentsTableTable,
                        InvoiceAdjustmentRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$InvoiceAdjustmentsTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $InvoiceAdjustmentsTableTable,
        InvoiceAdjustmentRow,
        $$InvoiceAdjustmentsTableTableFilterComposer,
        $$InvoiceAdjustmentsTableTableOrderingComposer,
        $$InvoiceAdjustmentsTableTableAnnotationComposer,
        $$InvoiceAdjustmentsTableTableCreateCompanionBuilder,
        $$InvoiceAdjustmentsTableTableUpdateCompanionBuilder,
        (
          InvoiceAdjustmentRow,
          BaseReferences<_$AppDatabase, $InvoiceAdjustmentsTableTable,
              InvoiceAdjustmentRow>
        ),
        InvoiceAdjustmentRow,
        PrefetchHooks Function()>;
typedef $$PaymentsTableTableCreateCompanionBuilder = PaymentsTableCompanion
    Function({
  required String id,
  required String businessId,
  Value<String?> customerId,
  required String paymentDate,
  required int amountPaise,
  Value<String> currencyCode,
  required String method,
  Value<String?> reference,
  Value<String?> note,
  Value<String> status,
  Value<int?> voidedAt,
  Value<String?> voidReason,
  required String idempotencyKey,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$PaymentsTableTableUpdateCompanionBuilder = PaymentsTableCompanion
    Function({
  Value<String> id,
  Value<String> businessId,
  Value<String?> customerId,
  Value<String> paymentDate,
  Value<int> amountPaise,
  Value<String> currencyCode,
  Value<String> method,
  Value<String?> reference,
  Value<String?> note,
  Value<String> status,
  Value<int?> voidedAt,
  Value<String?> voidReason,
  Value<String> idempotencyKey,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$PaymentsTableTableFilterComposer
    extends Composer<_$AppDatabase, $PaymentsTableTable> {
  $$PaymentsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paymentDate => $composableBuilder(
      column: $table.paymentDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountPaise => $composableBuilder(
      column: $table.amountPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reference => $composableBuilder(
      column: $table.reference, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get voidedAt => $composableBuilder(
      column: $table.voidedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get voidReason => $composableBuilder(
      column: $table.voidReason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
      column: $table.idempotencyKey,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$PaymentsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PaymentsTableTable> {
  $$PaymentsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paymentDate => $composableBuilder(
      column: $table.paymentDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountPaise => $composableBuilder(
      column: $table.amountPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reference => $composableBuilder(
      column: $table.reference, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get voidedAt => $composableBuilder(
      column: $table.voidedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get voidReason => $composableBuilder(
      column: $table.voidReason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
      column: $table.idempotencyKey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$PaymentsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaymentsTableTable> {
  $$PaymentsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => column);

  GeneratedColumn<String> get paymentDate => $composableBuilder(
      column: $table.paymentDate, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
      column: $table.amountPaise, builder: (column) => column);

  GeneratedColumn<String> get currencyCode => $composableBuilder(
      column: $table.currencyCode, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get voidedAt =>
      $composableBuilder(column: $table.voidedAt, builder: (column) => column);

  GeneratedColumn<String> get voidReason => $composableBuilder(
      column: $table.voidReason, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
      column: $table.idempotencyKey, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PaymentsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PaymentsTableTable,
    PaymentRow,
    $$PaymentsTableTableFilterComposer,
    $$PaymentsTableTableOrderingComposer,
    $$PaymentsTableTableAnnotationComposer,
    $$PaymentsTableTableCreateCompanionBuilder,
    $$PaymentsTableTableUpdateCompanionBuilder,
    (
      PaymentRow,
      BaseReferences<_$AppDatabase, $PaymentsTableTable, PaymentRow>
    ),
    PaymentRow,
    PrefetchHooks Function()> {
  $$PaymentsTableTableTableManager(_$AppDatabase db, $PaymentsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String?> customerId = const Value.absent(),
            Value<String> paymentDate = const Value.absent(),
            Value<int> amountPaise = const Value.absent(),
            Value<String> currencyCode = const Value.absent(),
            Value<String> method = const Value.absent(),
            Value<String?> reference = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int?> voidedAt = const Value.absent(),
            Value<String?> voidReason = const Value.absent(),
            Value<String> idempotencyKey = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PaymentsTableCompanion(
            id: id,
            businessId: businessId,
            customerId: customerId,
            paymentDate: paymentDate,
            amountPaise: amountPaise,
            currencyCode: currencyCode,
            method: method,
            reference: reference,
            note: note,
            status: status,
            voidedAt: voidedAt,
            voidReason: voidReason,
            idempotencyKey: idempotencyKey,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            Value<String?> customerId = const Value.absent(),
            required String paymentDate,
            required int amountPaise,
            Value<String> currencyCode = const Value.absent(),
            required String method,
            Value<String?> reference = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int?> voidedAt = const Value.absent(),
            Value<String?> voidReason = const Value.absent(),
            required String idempotencyKey,
            required int createdAt,
            required int updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              PaymentsTableCompanion.insert(
            id: id,
            businessId: businessId,
            customerId: customerId,
            paymentDate: paymentDate,
            amountPaise: amountPaise,
            currencyCode: currencyCode,
            method: method,
            reference: reference,
            note: note,
            status: status,
            voidedAt: voidedAt,
            voidReason: voidReason,
            idempotencyKey: idempotencyKey,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$PaymentsTableTable, PaymentRow>(table),
                    BaseReferences<_$AppDatabase, $PaymentsTableTable,
                        PaymentRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PaymentsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PaymentsTableTable,
    PaymentRow,
    $$PaymentsTableTableFilterComposer,
    $$PaymentsTableTableOrderingComposer,
    $$PaymentsTableTableAnnotationComposer,
    $$PaymentsTableTableCreateCompanionBuilder,
    $$PaymentsTableTableUpdateCompanionBuilder,
    (
      PaymentRow,
      BaseReferences<_$AppDatabase, $PaymentsTableTable, PaymentRow>
    ),
    PaymentRow,
    PrefetchHooks Function()>;
typedef $$PaymentAllocationsTableTableCreateCompanionBuilder
    = PaymentAllocationsTableCompanion Function({
  required String id,
  required String paymentId,
  required String invoiceId,
  required int amountPaise,
  required int createdAt,
  Value<int> rowid,
});
typedef $$PaymentAllocationsTableTableUpdateCompanionBuilder
    = PaymentAllocationsTableCompanion Function({
  Value<String> id,
  Value<String> paymentId,
  Value<String> invoiceId,
  Value<int> amountPaise,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$PaymentAllocationsTableTableFilterComposer
    extends Composer<_$AppDatabase, $PaymentAllocationsTableTable> {
  $$PaymentAllocationsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paymentId => $composableBuilder(
      column: $table.paymentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get invoiceId => $composableBuilder(
      column: $table.invoiceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amountPaise => $composableBuilder(
      column: $table.amountPaise, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$PaymentAllocationsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PaymentAllocationsTableTable> {
  $$PaymentAllocationsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paymentId => $composableBuilder(
      column: $table.paymentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get invoiceId => $composableBuilder(
      column: $table.invoiceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amountPaise => $composableBuilder(
      column: $table.amountPaise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$PaymentAllocationsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaymentAllocationsTableTable> {
  $$PaymentAllocationsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get paymentId =>
      $composableBuilder(column: $table.paymentId, builder: (column) => column);

  GeneratedColumn<String> get invoiceId =>
      $composableBuilder(column: $table.invoiceId, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
      column: $table.amountPaise, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PaymentAllocationsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PaymentAllocationsTableTable,
    PaymentAllocationRow,
    $$PaymentAllocationsTableTableFilterComposer,
    $$PaymentAllocationsTableTableOrderingComposer,
    $$PaymentAllocationsTableTableAnnotationComposer,
    $$PaymentAllocationsTableTableCreateCompanionBuilder,
    $$PaymentAllocationsTableTableUpdateCompanionBuilder,
    (
      PaymentAllocationRow,
      BaseReferences<_$AppDatabase, $PaymentAllocationsTableTable,
          PaymentAllocationRow>
    ),
    PaymentAllocationRow,
    PrefetchHooks Function()> {
  $$PaymentAllocationsTableTableTableManager(
      _$AppDatabase db, $PaymentAllocationsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentAllocationsTableTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentAllocationsTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentAllocationsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> paymentId = const Value.absent(),
            Value<String> invoiceId = const Value.absent(),
            Value<int> amountPaise = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PaymentAllocationsTableCompanion(
            id: id,
            paymentId: paymentId,
            invoiceId: invoiceId,
            amountPaise: amountPaise,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String paymentId,
            required String invoiceId,
            required int amountPaise,
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              PaymentAllocationsTableCompanion.insert(
            id: id,
            paymentId: paymentId,
            invoiceId: invoiceId,
            amountPaise: amountPaise,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$PaymentAllocationsTableTable,
                        PaymentAllocationRow>(table),
                    BaseReferences<_$AppDatabase, $PaymentAllocationsTableTable,
                        PaymentAllocationRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PaymentAllocationsTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $PaymentAllocationsTableTable,
        PaymentAllocationRow,
        $$PaymentAllocationsTableTableFilterComposer,
        $$PaymentAllocationsTableTableOrderingComposer,
        $$PaymentAllocationsTableTableAnnotationComposer,
        $$PaymentAllocationsTableTableCreateCompanionBuilder,
        $$PaymentAllocationsTableTableUpdateCompanionBuilder,
        (
          PaymentAllocationRow,
          BaseReferences<_$AppDatabase, $PaymentAllocationsTableTable,
              PaymentAllocationRow>
        ),
        PaymentAllocationRow,
        PrefetchHooks Function()>;
typedef $$AppSettingsTableTableCreateCompanionBuilder
    = AppSettingsTableCompanion Function({
  required String businessId,
  required String settingKey,
  required String valueJson,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$AppSettingsTableTableUpdateCompanionBuilder
    = AppSettingsTableCompanion Function({
  Value<String> businessId,
  Value<String> settingKey,
  Value<String> valueJson,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get settingKey => $composableBuilder(
      column: $table.settingKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get valueJson => $composableBuilder(
      column: $table.valueJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get settingKey => $composableBuilder(
      column: $table.settingKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get valueJson => $composableBuilder(
      column: $table.valueJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get settingKey => $composableBuilder(
      column: $table.settingKey, builder: (column) => column);

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AppSettingsTableTable,
    AppSettingRow,
    $$AppSettingsTableTableFilterComposer,
    $$AppSettingsTableTableOrderingComposer,
    $$AppSettingsTableTableAnnotationComposer,
    $$AppSettingsTableTableCreateCompanionBuilder,
    $$AppSettingsTableTableUpdateCompanionBuilder,
    (
      AppSettingRow,
      BaseReferences<_$AppDatabase, $AppSettingsTableTable, AppSettingRow>
    ),
    AppSettingRow,
    PrefetchHooks Function()> {
  $$AppSettingsTableTableTableManager(
      _$AppDatabase db, $AppSettingsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> businessId = const Value.absent(),
            Value<String> settingKey = const Value.absent(),
            Value<String> valueJson = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AppSettingsTableCompanion(
            businessId: businessId,
            settingKey: settingKey,
            valueJson: valueJson,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String businessId,
            required String settingKey,
            required String valueJson,
            required int createdAt,
            required int updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              AppSettingsTableCompanion.insert(
            businessId: businessId,
            settingKey: settingKey,
            valueJson: valueJson,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$AppSettingsTableTable, AppSettingRow>(table),
                    BaseReferences<_$AppDatabase, $AppSettingsTableTable,
                        AppSettingRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AppSettingsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AppSettingsTableTable,
    AppSettingRow,
    $$AppSettingsTableTableFilterComposer,
    $$AppSettingsTableTableOrderingComposer,
    $$AppSettingsTableTableAnnotationComposer,
    $$AppSettingsTableTableCreateCompanionBuilder,
    $$AppSettingsTableTableUpdateCompanionBuilder,
    (
      AppSettingRow,
      BaseReferences<_$AppDatabase, $AppSettingsTableTable, AppSettingRow>
    ),
    AppSettingRow,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BusinessProfileTableTableTableManager get businessProfileTable =>
      $$BusinessProfileTableTableTableManager(_db, _db.businessProfileTable);
  $$InvoiceSequencesTableTableTableManager get invoiceSequencesTable =>
      $$InvoiceSequencesTableTableTableManager(_db, _db.invoiceSequencesTable);
  $$CustomersTableTableTableManager get customersTable =>
      $$CustomersTableTableTableManager(_db, _db.customersTable);
  $$ProductsServicesTableTableTableManager get productsServicesTable =>
      $$ProductsServicesTableTableTableManager(_db, _db.productsServicesTable);
  $$InvoicesTableTableTableManager get invoicesTable =>
      $$InvoicesTableTableTableManager(_db, _db.invoicesTable);
  $$InvoiceItemsTableTableTableManager get invoiceItemsTable =>
      $$InvoiceItemsTableTableTableManager(_db, _db.invoiceItemsTable);
  $$InvoiceAdjustmentsTableTableTableManager get invoiceAdjustmentsTable =>
      $$InvoiceAdjustmentsTableTableTableManager(
          _db, _db.invoiceAdjustmentsTable);
  $$PaymentsTableTableTableManager get paymentsTable =>
      $$PaymentsTableTableTableManager(_db, _db.paymentsTable);
  $$PaymentAllocationsTableTableTableManager get paymentAllocationsTable =>
      $$PaymentAllocationsTableTableTableManager(
          _db, _db.paymentAllocationsTable);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
}
