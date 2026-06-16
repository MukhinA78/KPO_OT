"use strict";
(Object(typeof self !== 'undefined' ? self : this)["webpackChunkkpodocextension_bundles_react_app"] = Object(typeof self !== 'undefined' ? self : this)["webpackChunkkpodocextension_bundles_react_app"] || []).push([["api-mocks"],{

/***/ "./src/api-mocks/data/audit-mock-data.ts"
/*!***********************************************!*\
  !*** ./src/api-mocks/data/audit-mock-data.ts ***!
  \***********************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   getMockAuditResponse: () => (/* binding */ getMockAuditResponse)
/* harmony export */ });
const MOCK_AUDIT__ROWS = [
    {
        "AuditID": 1,
        "ObjectID": 1,
        "ObjectType": 2,
        "ObjectTypeName": "Document",
        "DDMID": null,
        "ProjectID": 61,
        "ProjectCode": "NULL",
        "ProjectName": "Test Project",
        "ContractorID": null,
        "ContractorCode": null,
        "ContractorName": null,
        "ContractID": null,
        "ContractCode": null,
        "ContractName": null,
        "DocumentID": null,
        "DocumentNumber": null,
        "KPODocumentNumber": null,
        "DocumentTitle": null,
        "DisciplineID": null,
        "DisciplineName": null,
        "GroupID": null,
        "UserID": 1000,
        "UserLogin": "Admin",
        "UserName": "N/A ",
        "Action": "test",
        "AttrName": "test",
        "Date": "2026-04-10T14:19:18",
        "IsUserID": 1,
        "OldValue": "1000",
        "NewValue": null
    },
    {
        "AuditID": 2,
        "ObjectID": 154,
        "ObjectType": 3,
        "ObjectTypeName": "Discipline",
        "DDMID": null,
        "ProjectID": 61,
        "ProjectCode": "NULL",
        "ProjectName": "Test Project",
        "ContractorID": null,
        "ContractorCode": null,
        "ContractorName": null,
        "ContractID": null,
        "ContractCode": null,
        "ContractName": null,
        "DocumentID": null,
        "DocumentNumber": null,
        "KPODocumentNumber": null,
        "DocumentTitle": null,
        "DisciplineID": 154,
        "DisciplineName": "test test",
        "GroupID": 50392,
        "UserID": 11525417,
        "UserLogin": "MorozM",
        "UserName": "Morozov Maxim",
        "Action": "Add engineer",
        "AttrName": "Responsible engineer",
        "Date": "2026-04-10T14:20:02",
        "IsUserID": 1,
        "OldValue": null,
        "NewValue": "11525417"
    },
    {
        "AuditID": 3,
        "ObjectID": 154,
        "ObjectType": 3,
        "ObjectTypeName": "Discipline",
        "DDMID": null,
        "ProjectID": 61,
        "ProjectCode": "NULL",
        "ProjectName": "Test Project",
        "ContractorID": null,
        "ContractorCode": null,
        "ContractorName": null,
        "ContractID": null,
        "ContractCode": null,
        "ContractName": null,
        "DocumentID": null,
        "DocumentNumber": null,
        "KPODocumentNumber": null,
        "DocumentTitle": null,
        "DisciplineID": 154,
        "DisciplineName": "test test",
        "GroupID": 50392,
        "UserID": 11525417,
        "UserLogin": "MorozM",
        "UserName": "Morozov Maxim",
        "Action": "Delete engineer",
        "AttrName": "Responsible engineer",
        "Date": "2026-04-10T14:20:39",
        "IsUserID": 1,
        "OldValue": "11525417",
        "NewValue": null
    },
];
function getMockAuditResponse() {
    return {
        results: {
            data: MOCK_AUDIT__ROWS,
            totalCount: MOCK_AUDIT__ROWS.length,
        },
    };
}


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-access-rights.ts"
/*!*********************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-access-rights.ts ***!
  \*********************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockAccessRightsData: () => (/* binding */ mockAccessRightsData)
/* harmony export */ });
/**
 * Реальные данные прав доступа (getAccesGroupForEditDictsContentSettings) для моков.
 */
const mockAccessRightsData = {
    data: [
        { dictionaryID: 47000, groupsData: [{ groupID: '2822861', groupName: '"HR : Recritment"' }] },
        { dictionaryID: 50004, groupsData: [{ groupID: '3811592', groupName: '"EDPM DCC"' }, { groupID: '3981822', groupName: '"EDPM Administrators"' }] },
        { dictionaryID: 50010, groupsData: [{ groupID: '3811592', groupName: '"EDPM DCC"' }, { groupID: '3981822', groupName: '"EDPM Administrators"' }] },
        { dictionaryID: 50011, groupsData: [{ groupID: '3811592', groupName: '"EDPM DCC"' }, { groupID: '3981822', groupName: '"EDPM Administrators"' }] },
        { dictionaryID: 50008, groupsData: [{ groupID: '3981822', groupName: '"EDPM Administrators"' }] },
        { dictionaryID: 53001, groupsData: [{ groupID: '3981822', groupName: '"EDPM Administrators"' }] },
        { dictionaryID: 53002, groupsData: [{ groupID: '3981822', groupName: '"EDPM Administrators"' }] },
        { dictionaryID: 53003, groupsData: [{ groupID: '3981822', groupName: '"EDPM Administrators"' }] },
        { dictionaryID: 50013, groupsData: [{ groupID: '3811592', groupName: 'EDPM DCC' }, { groupID: '3981822', groupName: 'EDPM Administrators' }, { groupID: '850318', groupName: 'Admins' }] },
        { dictionaryID: 46008, groupsData: [{ groupID: '2623224', groupName: 'AKS_KPO : Correspondence : General Director Office' }, { groupID: '2624026', groupName: 'AKS_KPO : AFE : Finance Administrators' }, { groupID: '850318', groupName: 'Admins' }] },
        { dictionaryID: 30201, groupsData: [{ groupID: '5627577', groupName: 'Astana Office : JOC Resolution : JOC Secretary' }] },
        { dictionaryID: 33004, groupsData: [{ groupID: '7470187', groupName: 'Marketing : Business Processes : MKT Customs Specialist' }] },
        { dictionaryID: 33005, groupsData: [{ groupID: '7470187', groupName: 'Marketing : Business Processes : MKT Customs Specialist' }] },
        { dictionaryID: 33014, groupsData: [{ groupID: '7470187', groupName: 'Marketing : Business Processes : MKT Customs Specialist' }] },
        { dictionaryID: 33010, groupsData: [{ groupID: '7470187', groupName: 'Marketing : Business Processes : MKT Customs Specialist' }] },
        { dictionaryID: 33008, groupsData: [{ groupID: '7469968', groupName: 'Marketing : Business Processes : MBS Specialist' }, { groupID: '7471507', groupName: 'Marketing : Business Processes : C&G Coordinator' }] },
        { dictionaryID: 33007, groupsData: [{ groupID: '7469968', groupName: 'Marketing : Business Processes : MBS Specialist' }, { groupID: '7471507', groupName: 'Marketing : Business Processes : C&G Coordinator' }] },
        { dictionaryID: 33006, groupsData: [{ groupID: '7469968', groupName: 'Marketing : Business Processes : MBS Specialist' }, { groupID: '7471507', groupName: 'Marketing : Business Processes : C&G Coordinator' }] },
        { dictionaryID: 33011, groupsData: [{ groupID: '7469968', groupName: 'Marketing : Business Processes : MBS Specialist' }, { groupID: '7471507', groupName: 'Marketing : Business Processes : C&G Coordinator' }] },
        { dictionaryID: 33012, groupsData: [{ groupID: '7471837', groupName: 'Marketing : Business Processes : MBS Cost Control Specialist' }] },
        { dictionaryID: 33015, groupsData: [{ groupID: '7471837', groupName: 'Marketing : Business Processes : MBS Cost Control Specialist' }] },
        { dictionaryID: 33016, groupsData: [{ groupID: '7471837', groupName: 'Marketing : Business Processes : MBS Cost Control Specialist' }] },
        { dictionaryID: 33017, groupsData: [{ groupID: '7471837', groupName: 'Marketing : Business Processes : MBS Cost Control Specialist' }] },
        { dictionaryID: 33018, groupsData: [{ groupID: '7471837', groupName: 'Marketing : Business Processes : MBS Cost Control Specialist' }] },
        { dictionaryID: 33021, groupsData: [{ groupID: '7469968', groupName: 'Marketing : Business Processes : MBS Specialist' }, { groupID: '7471507', groupName: 'Marketing : Business Processes : C&G Coordinator' }] },
    ],
    errMsg: '',
    ok: true,
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-data.ts"
/*!************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-data.ts ***!
  \************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   getMockDictionaryColumnsByDictId: () => (/* binding */ getMockDictionaryColumnsByDictId),
/* harmony export */   getMockDictionaryDataByDictId: () => (/* binding */ getMockDictionaryDataByDictId),
/* harmony export */   getMockFormSchemaByDictId: () => (/* binding */ getMockFormSchemaByDictId),
/* harmony export */   mockAccessRights: () => (/* binding */ mockAccessRights),
/* harmony export */   mockDeleteResponse: () => (/* binding */ mockDeleteResponse),
/* harmony export */   mockDictionariesList: () => (/* binding */ mockDictionariesList),
/* harmony export */   mockDictionaryColumns: () => (/* binding */ mockDictionaryColumns),
/* harmony export */   mockDictionaryData: () => (/* binding */ mockDictionaryData),
/* harmony export */   mockFormSchema: () => (/* binding */ mockFormSchema),
/* harmony export */   mockSaveResponse: () => (/* binding */ mockSaveResponse)
/* harmony export */ });
/* harmony import */ var _mock_dictionaries_list__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./mock-dictionaries-list */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionaries-list.ts");
/* harmony import */ var _mock_access_rights__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! ./mock-access-rights */ "./src/api-mocks/data/dictionaries-mocks/mock-access-rights.ts");
/* harmony import */ var _mock_dictionary_data__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! ./mock-dictionary-data */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data.ts");
/* harmony import */ var _mock_dictionary_data_50004__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! ./mock-dictionary-data-50004 */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-50004.ts");
/* harmony import */ var _mock_dictionary_data_50011__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! ./mock-dictionary-data-50011 */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-50011.ts");
/* harmony import */ var _mock_dictionary_data_50008__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! ./mock-dictionary-data-50008 */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-50008.ts");
/* harmony import */ var _mock_dictionary_data_53001__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! ./mock-dictionary-data-53001 */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-53001.ts");
/* harmony import */ var _mock_dictionary_data_53002__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! ./mock-dictionary-data-53002 */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-53002.ts");
/* harmony import */ var _mock_dictionary_data_53003__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! ./mock-dictionary-data-53003 */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-53003.ts");
/* harmony import */ var _mock_dictionary_columns__WEBPACK_IMPORTED_MODULE_9__ = __webpack_require__(/*! ./mock-dictionary-columns */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns.ts");
/* harmony import */ var _mock_dictionary_columns_50004__WEBPACK_IMPORTED_MODULE_10__ = __webpack_require__(/*! ./mock-dictionary-columns-50004 */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-50004.ts");
/* harmony import */ var _mock_dictionary_columns_50011__WEBPACK_IMPORTED_MODULE_11__ = __webpack_require__(/*! ./mock-dictionary-columns-50011 */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-50011.ts");
/* harmony import */ var _mock_dictionary_columns_50008__WEBPACK_IMPORTED_MODULE_12__ = __webpack_require__(/*! ./mock-dictionary-columns-50008 */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-50008.ts");
/* harmony import */ var _mock_dictionary_columns_53001__WEBPACK_IMPORTED_MODULE_13__ = __webpack_require__(/*! ./mock-dictionary-columns-53001 */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-53001.ts");
/* harmony import */ var _mock_dictionary_columns_53002__WEBPACK_IMPORTED_MODULE_14__ = __webpack_require__(/*! ./mock-dictionary-columns-53002 */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-53002.ts");
/* harmony import */ var _mock_dictionary_columns_53003__WEBPACK_IMPORTED_MODULE_15__ = __webpack_require__(/*! ./mock-dictionary-columns-53003 */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-53003.ts");
/* harmony import */ var _mock_form_schema__WEBPACK_IMPORTED_MODULE_16__ = __webpack_require__(/*! ./mock-form-schema */ "./src/api-mocks/data/dictionaries-mocks/mock-form-schema.ts");
/* harmony import */ var _mock_form_schema_50004__WEBPACK_IMPORTED_MODULE_17__ = __webpack_require__(/*! ./mock-form-schema-50004 */ "./src/api-mocks/data/dictionaries-mocks/mock-form-schema-50004.ts");
/* harmony import */ var _mock_form_schema_50011__WEBPACK_IMPORTED_MODULE_18__ = __webpack_require__(/*! ./mock-form-schema-50011 */ "./src/api-mocks/data/dictionaries-mocks/mock-form-schema-50011.ts");
/* harmony import */ var _mock_form_schema_50008__WEBPACK_IMPORTED_MODULE_19__ = __webpack_require__(/*! ./mock-form-schema-50008 */ "./src/api-mocks/data/dictionaries-mocks/mock-form-schema-50008.ts");
/* harmony import */ var _mock_form_schema_53001__WEBPACK_IMPORTED_MODULE_20__ = __webpack_require__(/*! ./mock-form-schema-53001 */ "./src/api-mocks/data/dictionaries-mocks/mock-form-schema-53001.ts");
/* harmony import */ var _mock_form_schema_53002__WEBPACK_IMPORTED_MODULE_21__ = __webpack_require__(/*! ./mock-form-schema-53002 */ "./src/api-mocks/data/dictionaries-mocks/mock-form-schema-53002.ts");
/* harmony import */ var _mock_form_schema_53003__WEBPACK_IMPORTED_MODULE_22__ = __webpack_require__(/*! ./mock-form-schema-53003 */ "./src/api-mocks/data/dictionaries-mocks/mock-form-schema-53003.ts");
/* harmony import */ var _mock_dictionary_store__WEBPACK_IMPORTED_MODULE_23__ = __webpack_require__(/*! ./mock-dictionary-store */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-store.ts");
/**
 * Мок-данные для API справочников (dev / mock-режим).
 * Заполнены реальными ответами API.
 * DATA, COLUMNS, FORM_SCHEMA возвращаются по dictId (50010, 50004, 50011, 50008, 53003 — DDM Roles).
 */
























/** Мок списка справочников (getDictionaries) — реальные данные */
const mockDictionariesList = _mock_dictionaries_list__WEBPACK_IMPORTED_MODULE_0__.mockDictionariesListData;
/** Мок прав доступа (getAccesGroupForEditDictsContentSettings) — реальные данные */
const mockAccessRights = _mock_access_rights__WEBPACK_IMPORTED_MODULE_1__.mockAccessRightsData;
const DATA_BY_DICT_ID = {
    50010: _mock_dictionary_data__WEBPACK_IMPORTED_MODULE_2__.mockDictionaryData50010,
    50004: _mock_dictionary_data_50004__WEBPACK_IMPORTED_MODULE_3__.mockDictionaryData50004,
    50011: _mock_dictionary_data_50011__WEBPACK_IMPORTED_MODULE_4__.mockDictionaryData50011,
    50008: _mock_dictionary_data_50008__WEBPACK_IMPORTED_MODULE_5__.mockDictionaryData50008,
    53001: _mock_dictionary_data_53001__WEBPACK_IMPORTED_MODULE_6__.mockDictionaryData53001,
    53002: _mock_dictionary_data_53002__WEBPACK_IMPORTED_MODULE_7__.mockDictionaryData53002,
    53003: _mock_dictionary_data_53003__WEBPACK_IMPORTED_MODULE_8__.mockDictionaryData53003,
};
const COLUMNS_BY_DICT_ID = {
    50010: _mock_dictionary_columns__WEBPACK_IMPORTED_MODULE_9__.mockDictionaryColumns50010,
    50004: _mock_dictionary_columns_50004__WEBPACK_IMPORTED_MODULE_10__.mockDictionaryColumns50004,
    50011: _mock_dictionary_columns_50011__WEBPACK_IMPORTED_MODULE_11__.mockDictionaryColumns50011,
    50008: _mock_dictionary_columns_50008__WEBPACK_IMPORTED_MODULE_12__.mockDictionaryColumns50008,
    53001: _mock_dictionary_columns_53001__WEBPACK_IMPORTED_MODULE_13__.mockDictionaryColumns53001,
    53002: _mock_dictionary_columns_53002__WEBPACK_IMPORTED_MODULE_14__.mockDictionaryColumns53002,
    53003: _mock_dictionary_columns_53003__WEBPACK_IMPORTED_MODULE_15__.mockDictionaryColumns53003,
};
const FORM_SCHEMA_BY_DICT_ID = {
    50010: _mock_form_schema__WEBPACK_IMPORTED_MODULE_16__.mockFormSchema50010,
    50004: _mock_form_schema_50004__WEBPACK_IMPORTED_MODULE_17__.mockFormSchema50004,
    50011: _mock_form_schema_50011__WEBPACK_IMPORTED_MODULE_18__.mockFormSchema50011,
    50008: _mock_form_schema_50008__WEBPACK_IMPORTED_MODULE_19__.mockFormSchema50008,
    53001: _mock_form_schema_53001__WEBPACK_IMPORTED_MODULE_20__.mockFormSchema53001,
    53002: _mock_form_schema_53002__WEBPACK_IMPORTED_MODULE_21__.mockFormSchema53002,
    53003: _mock_form_schema_53003__WEBPACK_IMPORTED_MODULE_22__.mockFormSchema53003,
};
/** Мок данных справочника по dictId (GetDictionaryDataForUI). С учётом патчей из saveValue — реактивно. */
function getMockDictionaryDataByDictId(dictId) {
    const base = DATA_BY_DICT_ID[dictId] ?? _mock_dictionary_data__WEBPACK_IMPORTED_MODULE_2__.mockDictionaryData50010;
    return (0,_mock_dictionary_store__WEBPACK_IMPORTED_MODULE_23__.getDictionaryDataWithPatches)(dictId, base);
}
/** Мок колонок справочника по dictId (getDictionaryColumns). По умолчанию 50010. */
function getMockDictionaryColumnsByDictId(dictId) {
    return COLUMNS_BY_DICT_ID[dictId] ?? _mock_dictionary_columns__WEBPACK_IMPORTED_MODULE_9__.mockDictionaryColumns50010;
}
/** Мок схемы полей формы по dictId (getDictionaryFieldsForUI). По умолчанию 50010. */
function getMockFormSchemaByDictId(dictId) {
    return FORM_SCHEMA_BY_DICT_ID[dictId] ?? _mock_form_schema__WEBPACK_IMPORTED_MODULE_16__.mockFormSchema50010;
}
/** Мок данных справочника (GetDictionaryDataForUI) — по умолчанию 50010, для адаптера используйте getMockDictionaryDataByDictId */
const mockDictionaryData = _mock_dictionary_data__WEBPACK_IMPORTED_MODULE_2__.mockDictionaryData50010;
/** Мок колонок справочника (getDictionaryColumns) — по умолчанию 50010, для адаптера используйте getMockDictionaryColumnsByDictId */
const mockDictionaryColumns = _mock_dictionary_columns__WEBPACK_IMPORTED_MODULE_9__.mockDictionaryColumns50010;
/** Мок схемы полей формы (getDictionaryFieldsForUI) — по умолчанию 50010, для адаптера используйте getMockFormSchemaByDictId */
const mockFormSchema = _mock_form_schema__WEBPACK_IMPORTED_MODULE_16__.mockFormSchema50010;
/** Мок ответа сохранения (saveValue) */
const mockSaveResponse = {
    results: { errMsg: '', OK: true },
};
/** Мок ответа удаления (DeleteRecord) */
const mockDeleteResponse = {
    results: { errMsg: '', OK: true },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-dictionaries-list.ts"
/*!*************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-dictionaries-list.ts ***!
  \*************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockDictionariesListData: () => (/* binding */ mockDictionariesListData)
/* harmony export */ });
/**
 * Реальные данные списка справочников (getDictionaries) для моков.
 */
const mockDictionariesListData = [
    { ID: 16, DisplayName__en_US: '16.  Comments / Remarks Templates', TableName: 'PMEDocsDictionary_Remarks', DictType: 1, Description__en_US: '' },
    { ID: 17, DisplayName__en_US: '17.  Comments / Remarks Templates Groups', TableName: 'PMEDocsDictionary_RemarksGroups', DictType: 0, Description__en_US: '' },
    { ID: 10001, DisplayName__en_US: '10001.  Business Workspace Roles', TableName: 'PMEDocsDictionary_BWRoles', DictType: 0, Description__en_US: 'Dictionary "Business Workspace Roles" is used to assign users to roles in the Planned Maintenance work process.' },
    { ID: 10002, DisplayName__en_US: '10002.  Parameters', TableName: 'SAPDM_PARAMETERS', DictType: 0, Description__en_US: 'Parameters' },
    { ID: 10003, DisplayName__en_US: '10003.  Settings', TableName: 'SAPDM_V_SETTINGS_DICT', DictType: 0, Description__en_US: 'Settings' },
    { ID: 20000, DisplayName__en_US: '20000.  Languages', TableName: 'KPO_Languages', DictType: 0, Description__en_US: 'Languages' },
    { ID: 20001, DisplayName__en_US: '20001.  Orgchart Positions', TableName: 'KPO_Orgchart_Positions', DictType: 0, Description__en_US: 'Orgchart positions dictionary' },
    { ID: 21000, DisplayName__en_US: '21000.  Engineering Projects', TableName: 'KPO_Engineering_Projects', DictType: 0, Description__en_US: 'Engineering Projects' },
    { ID: 21001, DisplayName__en_US: '21001.  Engineering Area Codes', TableName: 'KPO_Engineering_AreaCodes', DictType: 0, Description__en_US: 'Engineering Area Codes' },
    { ID: 21002, DisplayName__en_US: '21002.  Engineering Area Locations', TableName: 'KPO_Engineering_AreaLocations', DictType: 0, Description__en_US: 'Engineering Area Locations' },
    { ID: 21003, DisplayName__en_US: '21003.  Engineering Document Types', TableName: 'KPO_Engineering_DocumentTypes', DictType: 0, Description__en_US: 'Engineering Document Types' },
    { ID: 21004, DisplayName__en_US: '21004.  Engineering Locator Codes', TableName: 'KPO_Engineering_LocatorCodes', DictType: 0, Description__en_US: 'Engineering Locator Codes' },
    { ID: 21005, DisplayName__en_US: '21005.  Engineering Purposes', TableName: 'KPO_Engineering_Purposes', DictType: 0, Description__en_US: 'Engineering Purposes' },
    { ID: 21006, DisplayName__en_US: '21006.  Engineering Statuses', TableName: 'KPO_Engineering_Statuses', DictType: 0, Description__en_US: 'Engineering Statuses' },
    { ID: 21007, DisplayName__en_US: '21007.  Engineering Category Codes', TableName: 'KPO_Engineering_CategoryCodes', DictType: 0, Description__en_US: 'Engineering Category Codes' },
    { ID: 21100, DisplayName__en_US: '21100.  Disciplines', TableName: 'KPO_Engineering_KGDBN_Disciplines', DictType: 0, Description__en_US: 'Disciplines' },
    { ID: 21101, DisplayName__en_US: '21101.  Document Types', TableName: 'KPO_Engineering_KGDBN_DocumentTypes', DictType: 0, Description__en_US: 'Document Types' },
    { ID: 21102, DisplayName__en_US: '21102.  Material Document Types', TableName: 'KPO_Engineering_KGDBN_MaterialDocumentTypes', DictType: 0, Description__en_US: 'Material Document Types' },
    { ID: 21103, DisplayName__en_US: '21103.  PO', TableName: 'KPO_Warehouse_PO', DictType: 0, Description__en_US: 'PO' },
    { ID: 21104, DisplayName__en_US: '21104.  Materials', TableName: 'KPO_Warehouse_Materials', DictType: 0, Description__en_US: 'Materials' },
    { ID: 22000, DisplayName__en_US: '22000.  Pub Document Types', TableName: 'KPO_Pub_DocumentTypes', DictType: 0, Description__en_US: 'Pub Document Types' },
    { ID: 22001, DisplayName__en_US: '22001.  Pub Projects', TableName: 'KPO_Pub_Projects', DictType: 0, Description__en_US: 'Pub Projects' },
    { ID: 22002, DisplayName__en_US: '22002.  Pub Suppliers', TableName: 'KPO_Pub_Suppliers', DictType: 0, Description__en_US: 'Pub Suppliers' },
    { ID: 22003, DisplayName__en_US: '22003.  Pub Purposes', TableName: 'KPO_Pub_Purposes', DictType: 0, Description__en_US: 'Pub Purposes' },
    { ID: 22004, DisplayName__en_US: '22004.  Pub Review Codes', TableName: 'KPO_Pub_ReviewCodes', DictType: 0, Description__en_US: 'Pub Review Codes' },
    { ID: 23000, DisplayName__en_US: '23000.  Warehouse Document Types', TableName: 'KPO_Warehouse_DocumentTypes', DictType: 0, Description__en_US: 'Warehouse Document Types' },
    { ID: 23001, DisplayName__en_US: '23001.  Warehouse Physical Location Rooms', TableName: 'KPO_Warehouse_LocationRooms', DictType: 0, Description__en_US: 'Warehouse Physical Location Rooms' },
    { ID: 23002, DisplayName__en_US: '23002.  Warehouse Physical Location Rows', TableName: 'KPO_Warehouse_LocationRows', DictType: 0, Description__en_US: 'Warehouse Physical Location Rows' },
    { ID: 23003, DisplayName__en_US: '23003.  Warehouse Physical Location Cabinets', TableName: 'KPO_Warehouse_LocationCabinets', DictType: 0, Description__en_US: 'Warehouse Physical Location Cabinets' },
    { ID: 23004, DisplayName__en_US: '23004.  Warehouse Physical Location Shelves', TableName: 'KPO_Warehouse_LocationShelves', DictType: 0, Description__en_US: 'Warehouse Physical Location Shelves' },
    { ID: 23005, DisplayName__en_US: '23005.  Warehouse Physical Location Folders', TableName: 'KPO_Warehouse_LocationFolders', DictType: 0, Description__en_US: 'Warehouse Physical Location Folders' },
    { ID: 23006, DisplayName__en_US: '23006.  Warehouse PO', TableName: 'KPO_Warehouse_PO', DictType: 0, Description__en_US: 'Warehouse PO' },
    { ID: 23007, DisplayName__en_US: '23007.  Warehouse Materials', TableName: 'KPO_Warehouse_Materials', DictType: 0, Description__en_US: 'Warehouse Materials' },
    { ID: 23008, DisplayName__en_US: '23008.  Warehouse Polines', TableName: 'KPO_Warehouse_Polines', DictType: 0, Description__en_US: 'Warehouse Polines' },
    { ID: 23009, DisplayName__en_US: '23009.  Warehouse Transaction Types', TableName: 'KPO_Warehouse_TransactionTypes', DictType: 0, Description__en_US: 'Warehouse Transaction Types' },
    { ID: 23010, DisplayName__en_US: '23010.  Warehouse Workorders', TableName: 'KPO_Warehouse_Workorders', DictType: 0, Description__en_US: 'Warehouse Workorders' },
    { ID: 23011, DisplayName__en_US: '23011.  Warehouse Certificates', TableName: 'KPO_Warehouse_Certificates', DictType: 0, Description__en_US: 'Warehouse Certificates' },
    { ID: 23012, DisplayName__en_US: '23012.  KPO_Warehouse_CONs', TableName: 'KPO_V_Warehouse_CONs', DictType: 0, Description__en_US: 'KPO_Warehouse_CONs' },
    { ID: 23020, DisplayName__en_US: '23020.  Warehouse Contracts', TableName: 'KPO_Warehouse_Contracts', DictType: 0, Description__en_US: 'Warehouse Contracts' },
    { ID: 23021, DisplayName__en_US: '23021.  Warehouse Call-Off Contracts', TableName: 'KPO_Warehouse_COCs', DictType: 0, Description__en_US: 'Warehouse Call-Off Contracts' },
    { ID: 24000, DisplayName__en_US: '24000.  Vendor Purposes', TableName: 'KPO_Vendor_Purposes', DictType: 0, Description__en_US: 'Vendor Purposes' },
    { ID: 24001, DisplayName__en_US: '24001.  Vendor Stauses', TableName: 'KPO_Vendor_Statuses', DictType: 0, Description__en_US: 'Vendor Stauses' },
    { ID: 24002, DisplayName__en_US: '24002.  Vendor Projects', TableName: 'KPO_Vendor_Projects', DictType: 0, Description__en_US: 'Vendor Projects' },
    { ID: 25000, DisplayName__en_US: '25000.  RPE Document Types', TableName: 'KPO_RPE_DocumentTypes', DictType: 0, Description__en_US: 'RPE Document Types' },
    { ID: 25001, DisplayName__en_US: '25001.  RPE Sections', TableName: 'KPO_RPE_Sections', DictType: 0, Description__en_US: 'RPE Sections' },
    { ID: 25002, DisplayName__en_US: '25002.  RPE Subjects', TableName: 'KPO_RPE_Subjects', DictType: 0, Description__en_US: 'RPE Subjects' },
    { ID: 28000, DisplayName__en_US: '28000.  DOCS Owner Groups', TableName: 'KPO_Docs_OwnerGroups', DictType: 0, Description__en_US: 'DOCS Owner Groups' },
    { ID: 28001, DisplayName__en_US: '28001.  DOCS Area Codes', TableName: 'KPO_Docs_AreaCodes', DictType: 0, Description__en_US: 'DOCS Area Codes' },
    { ID: 28002, DisplayName__en_US: '28002.  DOCS Disciplines', TableName: 'KPO_Docs_Disciplines', DictType: 0, Description__en_US: 'DOCS Disciplines' },
    { ID: 28003, DisplayName__en_US: '28003.  DOCS Document Types', TableName: 'KPO_Docs_DocumentTypes', DictType: 0, Description__en_US: 'DOCS Document Types' },
    { ID: 29000, DisplayName__en_US: '29000.  PM Document Types', TableName: 'KPO_PM_DocumentTypes', DictType: 0, Description__en_US: 'PM (CMMS) Document Types Dictionary' },
    { ID: 30000, DisplayName__en_US: '30000.  Astana Office Document Types', TableName: 'KPO_AstanaOffice_DocumentTypes', DictType: 0, Description__en_US: 'Astana Office Document Types' },
    { ID: 30100, DisplayName__en_US: '30100.  JOC Document Types', TableName: 'KPO_JOC_DocumentTypes', DictType: 0, Description__en_US: 'JOC Document Types' },
    { ID: 30101, DisplayName__en_US: '30101.  JOC Project Types', TableName: 'KPO_JOC_ProjectTypes', DictType: 0, Description__en_US: 'JOC Project Types' },
    { ID: 32000, DisplayName__en_US: '32000.  KPO Persons', TableName: 'KPO_Persons', DictType: 0, Description__en_US: 'KPO Persons' },
    { ID: 33000, DisplayName__en_US: '33000.  Marketing Document Types', TableName: 'KPO_Marketing_DocumentTypes', DictType: 0, Description__en_US: 'Marketing Document Types' },
    { ID: 35000, DisplayName__en_US: '35000.  Legal Document Types', TableName: 'KPO_Legal_DocumentTypes', DictType: 0, Description__en_US: 'Legal Document Types' },
    { ID: 36000, DisplayName__en_US: '36000.  CnP Activity Types', TableName: 'KPO_CnP_ActivityTypes', DictType: 0, Description__en_US: 'CnP Activity Types' },
    { ID: 36001, DisplayName__en_US: '36001.  CnP Contract Categories', TableName: 'KPO_CnP_ContractCategories', DictType: 0, Description__en_US: 'CnP Contract Categories' },
    { ID: 39100, DisplayName__en_US: '39100.  Vendors', TableName: 'KPO_Vendors', DictType: 0, Description__en_US: 'Vendors' },
    { ID: 40000, DisplayName__en_US: '40000.  MAX_A Document Types', TableName: 'KPO_MAX_A_DocumentTypes', DictType: 0, Description__en_US: 'MAX_A Document Types' },
    { ID: 42000, DisplayName__en_US: '42000.  Finance Profile Document Types', TableName: 'KPO_FIN_DocumentTypes', DictType: 0, Description__en_US: 'Finance Profile Document Types' },
    { ID: 43000, DisplayName__en_US: '43000.  HR Persons', TableName: 'KPO_HR_Persons', DictType: 0, Description__en_US: 'HR Persons' },
    { ID: 44000, DisplayName__en_US: '44000.  HSE Document Types', TableName: 'KPO_HSE_DocumentTypes', DictType: 0, Description__en_US: 'HSE Document Types' },
    { ID: 45000, DisplayName__en_US: '45000.  DEV_DIR Document Types', TableName: 'KPO_DEV_DIR_DocumentTypes', DictType: 0, Description__en_US: 'DEV_DIR Document Types' },
    { ID: 46000, DisplayName__en_US: '46000.  KPO Departments', TableName: 'KPO_KPO_Departments', DictType: 0, Description__en_US: 'KPO Departments' },
    { ID: 46001, DisplayName__en_US: '46001.  KPO Business Units', TableName: 'KPO_KPO_BusinessUnits', DictType: 0, Description__en_US: 'KPO Business Units' },
    { ID: 47000, DisplayName__en_US: '47000.  HR Persons', TableName: 'KPO_HR_Persons_Main', DictType: 0, Description__en_US: 'HR Persons' },
    { ID: 50004, DisplayName__en_US: '50004.  EDPM Purchase orders', TableName: 'KPO_EDPM_PurchaseOrders', DictType: 0, Description__en_US: 'EDPM Purchase orders' },
    { ID: 50005, DisplayName__en_US: '50005.  EDPM Return codes', TableName: 'KPO_EDPM_ReturnCodes', DictType: 0, Description__en_US: 'EDPM Return codes' },
    { ID: 50008, DisplayName__en_US: '50008.  EDPM Discipline Engineers', TableName: 'KPO_EDPM_DisciplineEngineers', DictType: 0, Description__en_US: 'EDPM Discipline Engineers' },
    { ID: 50010, DisplayName__en_US: '50010.  EDPM Project Names', TableName: 'KPO_EDPM_ProjectNames', DictType: 0, Description__en_US: 'EDPM Project Names' },
    { ID: 50011, DisplayName__en_US: '50011.  EDPM Supplier Names', TableName: 'KPO_EDPM_SupplierNames', DictType: 0, Description__en_US: 'EDPM Supplier Names' },
    { ID: 53001, DisplayName__en_US: '53001.  DDM Matrix statuses', TableName: 'KPO_DDM_MatrixStatuses', DictType: 0, Description__en_US: 'DDM Matrix statuses' },
    { ID: 53002, DisplayName__en_US: '53002.  DDM Document Statuses', TableName: 'KPO_DDM_DocumentStatuses', DictType: 0, Description__en_US: 'DDM Document Statuses' },
    { ID: 53003, DisplayName__en_US: '53003.  DDM Roles', TableName: 'KPO_DDM_Roles', DictType: 0, Description__en_US: 'DDM Roles' },
    { ID: 51200, DisplayName__en_US: '51200.  ConCom Document Types', TableName: 'KPO_ConCom_Document_Types', DictType: 0, Description__en_US: 'ConCom Document Types' },
    { ID: 52000, DisplayName__en_US: '52000.  WHU Project Types', TableName: 'KPO_WHU_ProjectTypes', DictType: 0, Description__en_US: 'Well Hook-Up Project Types' },
];


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-50004.ts"
/*!********************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-50004.ts ***!
  \********************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockDictionaryColumns50004: () => (/* binding */ mockDictionaryColumns50004)
/* harmony export */ });
/**
 * Мок getDictionaryColumns для справочника EDPM Purchase Orders (50004).
 */
const mockDictionaryColumns50004 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/getDictionaryColumns/50004',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        colRAWData: [
            { DisplayAttrName: 'Code', ID: 50013, DictId: 50004, InternalAttrName: 'Attr_Code', InternalDataType: 'String', DisplayOrder: 1, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Criticality', ID: 50042, DictId: 50004, InternalAttrName: 'Attr_Criticality', InternalDataType: 'String', DisplayOrder: 3, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '-', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Closed', ID: 50201, DictId: 50004, InternalAttrName: 'Attr_Closed', InternalDataType: 'Integer', DisplayOrder: 3, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: -1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Contractor', ID: 50053, DictId: 50004, InternalAttrName: 'Attr_Description', InternalDataType: 'DictRef', DisplayOrder: 2, IsRequired: 1, IsFiltering: 0, IsShowInTable: 1, IsShowInChoice: 0, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: '|', IsOrdering: 0, IsAPrimaryKey: 0, refDictId: 50011, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 500040, DateFormat: 'null', RootRef: null },
        ],
        compaundKeys: {
            Attr_Closed: 't2.[Attr_Closed]',
            Attr_Code: 't2.[Attr_Code]',
            Attr_Criticality: 't2.[Attr_Criticality]',
            ReferenceTableFieldPrefix_50011_Attr_Description: 't1.[Attr_Description]',
        },
        data: {
            columns: [
                { title: 'ID', width: '50', css: 'js-grid-dict-cell', align: 'center', name: null, sorting: 0, filtering: 0, order: null, type: 'number', editing: false, IsShowInAttribute: null, AttrValuesDivider: null },
                { title: 'Code', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_Code', sorting: 1, filtering: 1, order: 1, type: 'text', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { title: 'Criticality', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_Criticality', sorting: 1, filtering: 1, order: 3, type: 'text', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '-' },
                { title: 'Closed', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_Closed', sorting: 1, filtering: 1, order: 3, type: 'number', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { title: 'Contractor', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'ReferenceTableFieldPrefix_50011_Attr_Description', sorting: 1, filtering: 1, order: 10001, type: 'text', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '' },
            ],
            dict_type: {
                currentPK: 'Attr_RecordID',
                dictId: 50004,
                errMsg: '',
                OK: true,
                PK: ['Attr_RecordID', 'Attr_RecordID'],
                refDictId: [50011],
                refTableName: ['KPO_EDPM_SupplierNames'],
                type: 'compound',
            },
        },
        defaultSort: [
            { key: '[Attr_Code]', key1: 't2.[Attr_Code]', SortOrder: 10000 },
            { key: '[Attr_Criticality]', key1: 't2.[Attr_Criticality]', SortOrder: 10000 },
            { key: '[Attr_Description]', key1: 't2.[Attr_Description]', SortOrder: 500040 },
            { key: '[Attr_Closed]', key1: 't2.[Attr_Closed]', SortOrder: 10000 },
            { key: '[ReferenceTableFieldPrefix_50011_Attr_Description]', key1: 't1.[Attr_Description]', SortOrder: 10000 },
        ],
        errMsg: '',
        ok: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-50008.ts"
/*!********************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-50008.ts ***!
  \********************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockDictionaryColumns50008: () => (/* binding */ mockDictionaryColumns50008)
/* harmony export */ });
/**
 * Мок getDictionaryColumns для справочника EDPM Discipline Engineers (50008).
 */
const mockDictionaryColumns50008 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/getDictionaryColumns/50008',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        colRAWData: [
            { DisplayAttrName: 'Discipline', ID: 50081, DictId: 50008, InternalAttrName: 'Attr_Discipline', InternalDataType: 'String', DisplayOrder: 1, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10001, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Engineer Logins', ID: 50082, DictId: 50008, InternalAttrName: 'Attr_Engineers', InternalDataType: 'String', DisplayOrder: 2, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '-', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10002, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Shared Email', ID: 50083, DictId: 50008, InternalAttrName: 'Attr_SharedMail', InternalDataType: 'String', DisplayOrder: 3, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '-', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10003, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Lead', ID: 50084, DictId: 50008, InternalAttrName: 'Attr_LeadID', InternalDataType: 'Integer', DisplayOrder: 4, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10004, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Group ID', ID: 50085, DictId: 50008, InternalAttrName: 'Attr_GroupID', InternalDataType: 'Integer', DisplayOrder: 5, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10005, DateFormat: null, RootRef: null },
        ],
        compaundKeys: {
            Attr_Discipline: 't1.[Attr_Discipline]',
            Attr_Engineers: 't1.[Attr_Engineers]',
            Attr_SharedMail: 't1.[Attr_SharedMail]',
            Attr_LeadID: 't1.[Attr_LeadID]',
            Attr_GroupID: 't1.[Attr_GroupID]',
        },
        data: {
            columns: [
                { title: 'ID', width: '50', css: 'js-grid-dict-cell', align: 'center', name: null, sorting: 0, filtering: 0, order: null, type: 'number', editing: false, IsShowInAttribute: null, AttrValuesDivider: null },
                { title: 'Discipline', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_Discipline', sorting: 1, filtering: 1, order: 10001, type: 'text', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { title: 'Engineer Logins', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_Engineers', sorting: 1, filtering: 1, order: 10002, type: 'text', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '-' },
                { title: 'Shared Email', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_SharedMail', sorting: 1, filtering: 1, order: 10003, type: 'text', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '-' },
                { title: 'Lead', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_LeadID', sorting: 1, filtering: 1, order: 10004, type: 'number', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { title: 'Group ID', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_GroupID', sorting: 1, filtering: 1, order: 10005, type: 'number', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '' },
            ],
            dict_type: {
                currentPK: 'Attr_RecordID',
                dictId: 50008,
                errMsg: '',
                OK: true,
                PK: ['Attr_RecordID'],
                type: 'simple',
            },
        },
        defaultSort: [
            { key: '[Attr_Discipline]', key1: 't1.[Attr_Discipline]', SortOrder: 10001 },
            { key: '[Attr_Engineers]', key1: 't1.[Attr_Engineers]', SortOrder: 10002 },
            { key: '[Attr_SharedMail]', key1: 't1.[Attr_SharedMail]', SortOrder: 10003 },
            { key: '[Attr_LeadID]', key1: 't1.[Attr_LeadID]', SortOrder: 10004 },
            { key: '[Attr_GroupID]', key1: 't1.[Attr_GroupID]', SortOrder: 10005 },
        ],
        errMsg: '',
        ok: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-50011.ts"
/*!********************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-50011.ts ***!
  \********************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockDictionaryColumns50011: () => (/* binding */ mockDictionaryColumns50011)
/* harmony export */ });
/**
 * Мок getDictionaryColumns для справочника EDPM Supplier Names (50011).
 */
const mockDictionaryColumns50011 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/getDictionaryColumns/50011',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        colRAWData: [
            { DisplayAttrName: 'Contractor', ID: 50040, DictId: 50011, InternalAttrName: 'Attr_Description', InternalDataType: 'String', DisplayOrder: 1, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Location', ID: 50115, DictId: 50011, InternalAttrName: 'Attr_Location', InternalDataType: 'String', DisplayOrder: 0, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 0, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10001, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Location Rus', ID: 50116, DictId: 50011, InternalAttrName: 'Attr_LocationRUS', InternalDataType: 'String', DisplayOrder: 0, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 0, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10001, DateFormat: null, RootRef: null },
        ],
        compaundKeys: {
            Attr_Description: 't1.[Attr_Description]',
            Attr_Location: 't1.[Attr_Location]',
            Attr_LocationRUS: 't1.[Attr_LocationRUS]',
        },
        data: {
            columns: [
                { title: 'ID', width: '50', css: 'js-grid-dict-cell', align: 'center', name: null, sorting: 0, filtering: 0, order: null, type: 'number', editing: false, IsShowInAttribute: null, AttrValuesDivider: null },
                { title: 'Contractor', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_Description', sorting: 1, filtering: 1, order: 10001, type: 'text', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { title: 'Location', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_Location', sorting: 1, filtering: 1, order: 10000, type: 'text', editing: false, IsShowInAttribute: 0, AttrValuesDivider: '' },
                { title: 'Location Rus', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_LocationRUS', sorting: 1, filtering: 1, order: 10000, type: 'text', editing: false, IsShowInAttribute: 0, AttrValuesDivider: '' },
            ],
            dict_type: {
                currentPK: 'Attr_RecordID',
                dictId: 50011,
                errMsg: '',
                OK: true,
                PK: ['Attr_RecordID'],
                type: 'simple',
            },
        },
        defaultSort: [
            { key: '[Attr_Description]', key1: 't1.[Attr_Description]', SortOrder: 10000 },
            { key: '[Attr_Location]', key1: 't1.[Attr_Location]', SortOrder: 10001 },
            { key: '[Attr_LocationRUS]', key1: 't1.[Attr_LocationRUS]', SortOrder: 10001 },
        ],
        errMsg: '',
        ok: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-53001.ts"
/*!********************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-53001.ts ***!
  \********************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockDictionaryColumns53001: () => (/* binding */ mockDictionaryColumns53001)
/* harmony export */ });
/**
 * Мок getDictionaryColumns для справочника DDM Matrix statuses (53001).
 * Структура соответствует реальному ответу API.
 */
const mockDictionaryColumns53001 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/getDictionaryColumns/53001',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        colRAWData: [
            { DisplayAttrName: 'Status', ID: 53001, DictId: 53001, InternalAttrName: 'Attr_Code', InternalDataType: 'String', DisplayOrder: 1, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Description', ID: 53002, DictId: 53001, InternalAttrName: 'Attr_Description', InternalDataType: 'String', DisplayOrder: 2, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
        ],
        compaundKeys: {
            Attr_Code: 't1.[Attr_Code]',
            Attr_Description: 't1.[Attr_Description]',
        },
        data: {
            columns: [
                { title: 'ID', width: '50', css: 'js-grid-dict-cell', align: 'center', name: null, sorting: 0, filtering: 0, order: null, type: 'number', editing: false, IsShowInAttribute: null, AttrValuesDivider: null },
                { title: 'Status', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_Code', sorting: 1, filtering: 1, order: 10001, type: 'text', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { title: 'Description', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_Description', sorting: 1, filtering: 1, order: 10002, type: 'text', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '' },
            ],
            dict_type: {
                currentPK: 'Attr_RecordID',
                dictId: 53001,
                errMsg: '',
                OK: true,
                PK: ['Attr_RecordID'],
                refDictId: '',
                type: 'simple',
            },
            getDataSql: null,
        },
        defaultSort: [
            { key: '[Attr_Code]', key1: 't1.[Attr_Code]', SortOrder: 10000 },
            { key: '[Attr_Description]', key1: 't1.[Attr_Description]', SortOrder: 10000 },
        ],
        errMsg: '',
        ok: true,
        selectFieldsSQLStr: null,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-53002.ts"
/*!********************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-53002.ts ***!
  \********************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockDictionaryColumns53002: () => (/* binding */ mockDictionaryColumns53002)
/* harmony export */ });
/**
 * Мок getDictionaryColumns для справочника DDM Document Statuses (53002).
 */
const mockDictionaryColumns53002 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/getDictionaryColumns/53002',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        colRAWData: [
            { DisplayAttrName: 'Status', ID: 53004, DictId: 53002, InternalAttrName: 'Attr_Code', InternalDataType: 'String', DisplayOrder: 1, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Description', ID: 53005, DictId: 53002, InternalAttrName: 'Attr_Description', InternalDataType: 'String', DisplayOrder: 2, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
        ],
        compaundKeys: {
            Attr_Code: 't1.[Attr_Code]',
            Attr_Description: 't1.[Attr_Description]',
        },
        data: {
            columns: [
                { title: 'ID', width: '50', css: 'js-grid-dict-cell', align: 'center', name: null, sorting: 0, filtering: 0, order: null, type: 'number', editing: false, IsShowInAttribute: null, AttrValuesDivider: null },
                { title: 'Status', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_Code', sorting: 1, filtering: 1, order: 10001, type: 'text', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { title: 'Description', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_Description', sorting: 1, filtering: 1, order: 10002, type: 'text', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '' },
            ],
            dict_type: {
                currentPK: 'Attr_RecordID',
                dictId: 53002,
                errMsg: '',
                OK: true,
                PK: ['Attr_RecordID'],
                type: 'simple',
            },
        },
        defaultSort: [
            { key: '[Attr_Code]', key1: 't1.[Attr_Code]', SortOrder: 10000 },
            { key: '[Attr_Description]', key1: 't1.[Attr_Description]', SortOrder: 10000 },
        ],
        errMsg: '',
        ok: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-53003.ts"
/*!********************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns-53003.ts ***!
  \********************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockDictionaryColumns53003: () => (/* binding */ mockDictionaryColumns53003)
/* harmony export */ });
/**
 * Мок getDictionaryColumns для справочника DDM Roles (53003).
 */
const mockDictionaryColumns53003 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/getDictionaryColumns/53003',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        colRAWData: [
            { DisplayAttrName: 'Role', ID: 53007, DictId: 53003, InternalAttrName: 'Attr_Code', InternalDataType: 'String', DisplayOrder: 1, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Description', ID: 53008, DictId: 53003, InternalAttrName: 'Attr_Description', InternalDataType: 'String', DisplayOrder: 2, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
        ],
        compaundKeys: {
            Attr_Code: 't1.[Attr_Code]',
            Attr_Description: 't1.[Attr_Description]',
        },
        data: {
            columns: [
                { title: 'ID', width: '50', css: 'js-grid-dict-cell', align: 'center', name: null, sorting: 0, filtering: 0, order: null, type: 'number', editing: false, IsShowInAttribute: null, AttrValuesDivider: null },
                { title: 'Role', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_Code', sorting: 1, filtering: 1, order: 10001, type: 'text', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { title: 'Description', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_Description', sorting: 1, filtering: 1, order: 10002, type: 'text', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '' },
            ],
            dict_type: {
                currentPK: 'Attr_RecordID',
                dictId: 53003,
                errMsg: '',
                OK: true,
                PK: ['Attr_RecordID'],
                type: 'simple',
            },
        },
        defaultSort: [
            { key: '[Attr_Code]', key1: 't1.[Attr_Code]', SortOrder: 10000 },
            { key: '[Attr_Description]', key1: 't1.[Attr_Description]', SortOrder: 10000 },
        ],
        errMsg: '',
        ok: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns.ts"
/*!**************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-dictionary-columns.ts ***!
  \**************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockDictionaryColumns50010: () => (/* binding */ mockDictionaryColumns50010)
/* harmony export */ });
/**
 * Реальные данные колонок справочника (getDictionaryColumns) для моков — EDPM Project Names (50010).
 */
const mockDictionaryColumns50010 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/getDictionaryColumns/50010',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        colRAWData: [
            { DisplayAttrName: 'Project', ID: 50037, DictId: 50010, InternalAttrName: 'Attr_Description', InternalDataType: 'String', DisplayOrder: 1, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Closed', ID: 50202, DictId: 50010, InternalAttrName: 'Attr_Closed', InternalDataType: 'Integer', DisplayOrder: 3, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: -1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'ProjectRU', ID: 51817, DictId: 50010, InternalAttrName: 'Attr_DescriptionRU', InternalDataType: 'String', DisplayOrder: 3, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 0, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: ' | ', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 1, SortOrder: 500100, DateFormat: '', RootRef: null },
        ],
        compaundKeys: {
            Attr_Closed: 't1.[Attr_Closed]',
            Attr_Description: 't1.[Attr_Description]',
            Attr_DescriptionRU: 't1.[Attr_DescriptionRU]',
        },
        data: {
            columns: [
                { title: 'ID', width: '50', css: 'js-grid-dict-cell', align: 'center', name: null, sorting: 0, filtering: 0, order: null, type: 'number', editing: false, IsShowInAttribute: null, AttrValuesDivider: null },
                { title: 'Project', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_Description', sorting: 1, filtering: 1, order: 10001, type: 'text', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { title: 'ProjectRU', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_DescriptionRU', sorting: 1, filtering: 1, order: 10003, type: 'text', editing: false, IsShowInAttribute: 0, AttrValuesDivider: ' | ' },
                { title: 'Closed', width: '150', css: 'js-grid-dict-cell', align: 'center', name: 'Attr_Closed', sorting: 1, filtering: 1, order: 10003, type: 'number', editing: false, IsShowInAttribute: 1, AttrValuesDivider: '' },
            ],
            dict_type: {
                currentPK: 'Attr_RecordID',
                dictId: 50010,
                errMsg: '',
                OK: true,
                PK: ['Attr_RecordID'],
                type: 'simple',
            },
        },
        defaultSort: [
            { key: '[Attr_Description]', key1: 't1.[Attr_Description]', SortOrder: 10000 },
            { key: '[Attr_DescriptionRU]', key1: 't1.[Attr_DescriptionRU]', SortOrder: 500100 },
            { key: '[Attr_Closed]', key1: 't1.[Attr_Closed]', SortOrder: 10000 },
        ],
        errMsg: '',
        ok: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-50004.ts"
/*!*****************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-50004.ts ***!
  \*****************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockDictionaryData50004: () => (/* binding */ mockDictionaryData50004)
/* harmony export */ });
/**
 * Мок GetDictionaryDataForUI для справочника EDPM Purchase Orders (50004).
 */
const mockDictionaryData50004 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/GetDictionaryDataForUI/50004',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        data: {
            columnData: [
                { text: 'ID', flex: null, width: 40, dataIndex: 'Attr_RecordID', dataIndex_0: 'Attr_RecordID', renderer: null, autoWidth: true, xtype: null, format: null, sortable: null, hidden: false, order: null, type: null, editor: true, IsShowInAttribute: null, AttrValuesDivider: null },
                { text: 'Code', flex: 1, width: null, dataIndex: 'Attr_Code', dataIndex_0: 'Attr_Code', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 1, type: 'String', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { text: 'Criticality', flex: 1, width: null, dataIndex: 'Attr_Criticality', dataIndex_0: 'Attr_Criticality', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 3, type: 'String', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '-' },
                { text: 'Closed', flex: 1, width: null, dataIndex: 'Attr_Closed', dataIndex_0: 'Attr_Closed', renderer: null, autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 3, type: 'Integer', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { text: 'Contractor', flex: 1, width: null, dataIndex: 'ReferenceTableFieldPrefix_50011_Attr_Description', dataIndex_0: 'Attr_Description', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10001, type: 'String', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '' },
            ],
            currentPrimaryKey: 'Attr_RecordID',
            DicrionaryGridData: [
                { rownumber: 2, showInAttr: 1, showInSearch: 1, Attr_RecordID: 24, Attr_Code: 'AP/D/08/2717', Attr_Criticality: ' ', Attr_Closed: '', Attr_Description: 13, ReferenceTableFieldPrefix_50011_Attr_Description: 'Tecninco LLP / Caspy Eng. LLP' },
                { rownumber: 1, showInAttr: 1, showInSearch: 1, Attr_RecordID: 2, Attr_Code: 'AP/D/08/2717', Attr_Criticality: 'Critical/ShutDown', Attr_Closed: '', Attr_Description: 1, ReferenceTableFieldPrefix_50011_Attr_Description: 'Supplier 1' },
                { rownumber: 3, showInAttr: 1, showInSearch: 1, Attr_RecordID: 8, Attr_Code: 'AP/D/12/0756', Attr_Criticality: ' ', Attr_Closed: '', Attr_Description: '', ReferenceTableFieldPrefix_50011_Attr_Description: '' },
                { rownumber: 4, showInAttr: 1, showInSearch: 1, Attr_RecordID: 6, Attr_Code: 'AP/D/16/0122', Attr_Criticality: ' ', Attr_Closed: '', Attr_Description: '', ReferenceTableFieldPrefix_50011_Attr_Description: '' },
                { rownumber: 5, showInAttr: 1, showInSearch: 1, Attr_RecordID: 1, Attr_Code: 'AP/D/16/0320', Attr_Criticality: 'Critical/ShutDown', Attr_Closed: '', Attr_Description: '', ReferenceTableFieldPrefix_50011_Attr_Description: '' },
                { rownumber: 6, showInAttr: 1, showInSearch: 1, Attr_RecordID: 3, Attr_Code: 'AP/D/16/0583', Attr_Criticality: ' ', Attr_Closed: 1, Attr_Description: 10, ReferenceTableFieldPrefix_50011_Attr_Description: 'Worley Parsons/KGNT' },
                { rownumber: 7, showInAttr: 1, showInSearch: 1, Attr_RecordID: 12, Attr_Code: 'AP/D/19/0267', Attr_Criticality: ' ', Attr_Closed: '', Attr_Description: '', ReferenceTableFieldPrefix_50011_Attr_Description: '' },
                { rownumber: 8, showInAttr: 1, showInSearch: 1, Attr_RecordID: 32, Attr_Code: 'AP/D/19/0267', Attr_Criticality: ' ', Attr_Closed: '', Attr_Description: 8, ReferenceTableFieldPrefix_50011_Attr_Description: 'AKSAIGASPROJECT LLP' },
                { rownumber: 9, showInAttr: 1, showInSearch: 1, Attr_RecordID: 28, Attr_Code: 'AP/D/19/0268', Attr_Criticality: ' ', Attr_Closed: '', Attr_Description: 27, ReferenceTableFieldPrefix_50011_Attr_Description: 'NIPINEFTEGAS JSC' },
                { rownumber: 10, showInAttr: 1, showInSearch: 1, Attr_RecordID: 10, Attr_Code: 'AP/D/19/0789', Attr_Criticality: 'Critical', Attr_Closed: '', Attr_Description: 13, ReferenceTableFieldPrefix_50011_Attr_Description: 'Tecninco LLP / Caspy Eng. LLP' },
                { rownumber: 11, showInAttr: 1, showInSearch: 1, Attr_RecordID: 26, Attr_Code: 'AP/D/19/0954', Attr_Criticality: ' ', Attr_Closed: '', Attr_Description: 26, ReferenceTableFieldPrefix_50011_Attr_Description: 'Fluor KZ INC KZ Branch and Branch of KMG Engineering LLP KazNIPImunaigas Unincorporated Consortium' },
                { rownumber: 12, showInAttr: 1, showInSearch: 1, Attr_RecordID: 31, Attr_Code: 'AP/D/21/0082', Attr_Criticality: ' ', Attr_Closed: '', Attr_Description: 31, ReferenceTableFieldPrefix_50011_Attr_Description: 'Terralink (Test)' },
                { rownumber: 13, showInAttr: 1, showInSearch: 1, Attr_RecordID: 33, Attr_Code: 'AP/D/24/Test', Attr_Criticality: ' ', Attr_Closed: '', Attr_Description: 33, ReferenceTableFieldPrefix_50011_Attr_Description: 'Test Contractor' },
                { rownumber: 14, showInAttr: 1, showInSearch: 1, Attr_RecordID: 5, Attr_Code: 'AP/X/08/3642', Attr_Criticality: ' ', Attr_Closed: '', Attr_Description: '', ReferenceTableFieldPrefix_50011_Attr_Description: '' },
                { rownumber: 15, showInAttr: 1, showInSearch: 1, Attr_RecordID: 17, Attr_Code: 'AP/X/17/0575', Attr_Criticality: ' ', Attr_Closed: '', Attr_Description: '', ReferenceTableFieldPrefix_50011_Attr_Description: '' },
                { rownumber: 16, showInAttr: 1, showInSearch: 1, Attr_RecordID: 4, Attr_Code: 'AP/X/18/1071', Attr_Criticality: ' ', Attr_Closed: '', Attr_Description: '', ReferenceTableFieldPrefix_50011_Attr_Description: '' },
                { rownumber: 17, showInAttr: 1, showInSearch: 1, Attr_RecordID: 14, Attr_Code: 'AP/X/18/1263', Attr_Criticality: 'Critical', Attr_Closed: '', Attr_Description: '', ReferenceTableFieldPrefix_50011_Attr_Description: '' },
                { rownumber: 18, showInAttr: 1, showInSearch: 1, Attr_RecordID: 15, Attr_Code: 'AP/X/19/0161', Attr_Criticality: ' ', Attr_Closed: '', Attr_Description: '', ReferenceTableFieldPrefix_50011_Attr_Description: '' },
                { rownumber: 19, showInAttr: 1, showInSearch: 1, Attr_RecordID: 11, Attr_Code: 'AP/X/19/0518', Attr_Criticality: ' ', Attr_Closed: '', Attr_Description: '', ReferenceTableFieldPrefix_50011_Attr_Description: '' },
                { rownumber: 20, showInAttr: 1, showInSearch: 1, Attr_RecordID: 16, Attr_Code: 'AP/X/19/0802', Attr_Criticality: ' ', Attr_Closed: '', Attr_Description: '', ReferenceTableFieldPrefix_50011_Attr_Description: '' },
            ],
            filtersData: [
                { text: 'Code', width: null, name: 'ReferenceTableFieldPrefix_50004_Attr_Code', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Code', store: null, valueField: null, displayField: null, value: null, editable: true },
                { text: 'Criticality', width: null, name: 'ReferenceTableFieldPrefix_50004_Attr_Criticality', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Criticality', store: null, valueField: null, displayField: null, value: null, editable: true },
                { text: 'Closed', width: null, name: 'ReferenceTableFieldPrefix_50004_Attr_Closed', autoWidth: true, xtype: 'numberfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Closed', store: null, valueField: null, displayField: null, value: null, editable: true },
                { text: 'Contractor', width: null, name: 'ReferenceTableFieldPrefix_50011_Attr_Description', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Contractor', store: null, valueField: null, displayField: null, value: null, editable: true },
            ],
            filtersValueData: '[]',
            isMainCascadDict: false,
            permissions: { addDel: true, modify: true, see: true },
            totalCount: 32,
        },
        ok: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-50008.ts"
/*!*****************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-50008.ts ***!
  \*****************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockDictionaryData50008: () => (/* binding */ mockDictionaryData50008)
/* harmony export */ });
/* harmony import */ var _api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! @api-mocks/data/matrix-mock-data */ "./src/api-mocks/data/matrix-mock-data.ts");
/**
 * Мок GetDictionaryDataForUI для справочника EDPM Discipline Engineers (50008).
 * Данные из единого источника MOCK_DISCIPLINE_RECORDS (настройки дисциплин и справочник — одни и те же по disciplineId).
 */

const DicrionaryGridData = _api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_0__.MOCK_DISCIPLINE_RECORDS.map((r, i) => ({
    rownumber: i + 1,
    Attr_RecordID: r.id,
    Attr_Discipline: r.name,
    Attr_Engineers: r.engineers,
    Attr_SharedMail: r.email,
    Attr_LeadID: r.leadId ?? '',
    Attr_GroupID: r.groupId ?? '',
    showInAttr: 1,
    showInSearch: 1,
}));
const mockDictionaryData50008 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/GetDictionaryDataForUI/50008',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        data: {
            columnData: [
                { text: 'ID', flex: null, width: 40, dataIndex: 'Attr_RecordID', dataIndex_0: 'Attr_RecordID', renderer: null, autoWidth: true, xtype: null, format: null, sortable: null, hidden: false, order: null, type: null, editor: true, IsShowInAttribute: null, AttrValuesDivider: null },
                { text: 'Discipline', flex: 1, width: null, dataIndex: 'Attr_Discipline', dataIndex_0: 'Attr_Discipline', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10001, type: 'String', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { text: 'Engineer Logins', flex: 1, width: null, dataIndex: 'Attr_Engineers', dataIndex_0: 'Attr_Engineers', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10002, type: 'String', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '-' },
                { text: 'Shared Email', flex: 1, width: null, dataIndex: 'Attr_SharedMail', dataIndex_0: 'Attr_SharedMail', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10003, type: 'String', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '-' },
                { text: 'Lead', flex: 1, width: null, dataIndex: 'Attr_LeadID', dataIndex_0: 'Attr_LeadID', renderer: null, autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10004, type: 'Integer', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { text: 'Group ID', flex: 1, width: null, dataIndex: 'Attr_GroupID', dataIndex_0: 'Attr_GroupID', renderer: null, autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10005, type: 'Integer', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '' },
            ],
            currentPrimaryKey: 'Attr_RecordID',
            DicrionaryGridData,
            filtersData: [
                { text: 'Discipline', width: null, name: 'ReferenceTableFieldPrefix_50008_Attr_Discipline', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Discipline', store: null, valueField: null, displayField: null, value: null, editable: true },
                { text: 'Engineer Logins', width: null, name: 'ReferenceTableFieldPrefix_50008_Attr_Engineers', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Engineer Logins', store: null, valueField: null, displayField: null, value: null, editable: true },
                { text: 'Shared Email', width: null, name: 'ReferenceTableFieldPrefix_50008_Attr_SharedMail', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Shared Email', store: null, valueField: null, displayField: null, value: null, editable: true },
                { text: 'Lead', width: null, name: 'ReferenceTableFieldPrefix_50008_Attr_LeadID', autoWidth: true, xtype: 'numberfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Lead', store: null, valueField: null, displayField: null, value: null, editable: true },
                { text: 'Group ID', width: null, name: 'ReferenceTableFieldPrefix_50008_Attr_GroupID', autoWidth: true, xtype: 'numberfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Group ID', store: null, valueField: null, displayField: null, value: null, editable: true },
            ],
            filtersValueData: '[]',
            isMainCascadDict: false,
            permissions: { addDel: true, modify: true, see: true },
            totalCount: DicrionaryGridData.length,
        },
        ok: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-50011.ts"
/*!*****************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-50011.ts ***!
  \*****************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockDictionaryData50011: () => (/* binding */ mockDictionaryData50011)
/* harmony export */ });
/**
 * Мок GetDictionaryDataForUI для справочника EDPM Supplier Names (50011).
 */
const mockDictionaryData50011 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/GetDictionaryDataForUI/50011',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        data: {
            columnData: [
                { text: 'ID', flex: null, width: 40, dataIndex: 'Attr_RecordID', dataIndex_0: 'Attr_RecordID', renderer: null, autoWidth: true, xtype: null, format: null, sortable: null, hidden: false, order: null, type: null, editor: true, IsShowInAttribute: null, AttrValuesDivider: null },
                { text: 'Contractor', flex: 1, width: null, dataIndex: 'Attr_Description', dataIndex_0: 'Attr_Description', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10001, type: 'String', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { text: 'Location', flex: 1, width: null, dataIndex: 'Attr_Location', dataIndex_0: 'Attr_Location', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10000, type: 'String', editor: true, IsShowInAttribute: 0, AttrValuesDivider: '' },
                { text: 'Location Rus', flex: 1, width: null, dataIndex: 'Attr_LocationRUS', dataIndex_0: 'Attr_LocationRUS', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10000, type: 'String', editor: true, IsShowInAttribute: 0, AttrValuesDivider: '' },
            ],
            currentPrimaryKey: 'Attr_RecordID',
            DicrionaryGridData: [
                { rownumber: 1, Attr_RecordID: 25, Attr_Code: '', Attr_Description: 'ABB LLP', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 2, Attr_RecordID: 8, Attr_Code: '', Attr_Description: 'AKSAIGASPROJECT LLP', showInAttr: 1, showInSearch: 1, Attr_Location: 'Karachaganak Oil & Gas Condensate Field, WKO', Attr_LocationRUS: 'Карачаганакское НГКМ, ЗКО' },
                { rownumber: 3, Attr_RecordID: 17, Attr_Code: '', Attr_Description: 'ALFA LAVAL OLMI SPA', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 4, Attr_RecordID: 15, Attr_Code: '', Attr_Description: 'ALPROM LLP', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 5, Attr_RecordID: 14, Attr_Code: '', Attr_Description: 'B0350-6010', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 6, Attr_RecordID: 3, Attr_Code: '', Attr_Description: 'Caspy Engineering LLP', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 7, Attr_RecordID: 11, Attr_Code: '', Attr_Description: 'ERREESSE SRL', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 8, Attr_RecordID: 16, Attr_Code: '', Attr_Description: 'FG VALVOLE S.R.L', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 9, Attr_RecordID: 5, Attr_Code: '', Attr_Description: 'Fluitek Orsenigo Valves', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 10, Attr_RecordID: 26, Attr_Code: '', Attr_Description: 'Fluor KZ INC KZ Branch and Branch of KMG Engineering LLP KazNIPImunaigas Unincorporated Consortium', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 11, Attr_RecordID: 24, Attr_Code: '', Attr_Description: 'Horns&Hooves', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 12, Attr_RecordID: 9, Attr_Code: '', Attr_Description: 'KAZ ENERGY SUPPLIERS LLP', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 13, Attr_RecordID: 18, Attr_Code: '', Attr_Description: 'KENTAU TRANSFORMER PLANT JSC', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 14, Attr_RecordID: 19, Attr_Code: '', Attr_Description: 'KPO', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 15, Attr_RecordID: 27, Attr_Code: '', Attr_Description: 'NIPINEFTEGAS JSC', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 16, Attr_RecordID: 1, Attr_Code: 'S1', Attr_Description: 'Supplier 1', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 17, Attr_RecordID: 2, Attr_Code: 'S2', Attr_Description: 'Supplier 2', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 18, Attr_RecordID: 6, Attr_Code: '', Attr_Description: 'Supplier 3', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 19, Attr_RecordID: 7, Attr_Code: '', Attr_Description: 'Supplier 4', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
                { rownumber: 20, Attr_RecordID: 20, Attr_Code: 'SPTM1', Attr_Description: 'Supplier PTM1', showInAttr: 1, showInSearch: 1, Attr_Location: '', Attr_LocationRUS: '' },
            ],
            filtersData: [
                { text: 'Contractor', width: null, name: 'ReferenceTableFieldPrefix_50011_Attr_Description', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Contractor', store: null, valueField: null, displayField: null, value: null, editable: true },
                { text: 'Location', width: null, name: 'ReferenceTableFieldPrefix_50011_Attr_Location', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Location', store: null, valueField: null, displayField: null, value: null, editable: true },
                { text: 'Location Rus', width: null, name: 'ReferenceTableFieldPrefix_50011_Attr_LocationRUS', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Location Rus', store: null, valueField: null, displayField: null, value: null, editable: true },
            ],
            filtersValueData: '[]',
            isMainCascadDict: false,
            permissions: { addDel: true, modify: true, see: true },
            totalCount: 29,
        },
        ok: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-53001.ts"
/*!*****************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-53001.ts ***!
  \*****************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockDictionaryData53001: () => (/* binding */ mockDictionaryData53001)
/* harmony export */ });
/**
 * Мок GetDictionaryDataForUI для справочника DDM Matrix statuses (53001).
 * Структура и ID соответствуют реальному ответу API.
 */
const mockDictionaryData53001 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/GetDictionaryDataForUI/53001',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        data: {
            columnData: [
                { text: 'ID', flex: null, width: 40, dataIndex: 'Attr_RecordID', dataIndex_0: 'Attr_RecordID', renderer: null, autoWidth: true, xtype: null, format: null, sortable: null, hidden: false, order: null, type: null, editor: true, IsShowInAttribute: null, AttrValuesDivider: null },
                { text: 'Status', flex: 1, width: null, dataIndex: 'Attr_Code', dataIndex_0: 'Attr_Code', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10001, type: 'String', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { text: 'Description', flex: 1, width: null, dataIndex: 'Attr_Description', dataIndex_0: 'Attr_Description', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10002, type: 'String', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '' },
            ],
            currentPrimaryKey: 'Attr_RecordID',
            DicrionaryGridData: [
                { rownumber: 1, Attr_RecordID: 4, Attr_Code: 'Approved', Attr_Description: 'The DDM matrix has been approved and can be used in EDPM processes. Editing is blocked.', showInAttr: 1, showInSearch: 1 },
                { rownumber: 2, Attr_RecordID: 6, Attr_Code: 'Archived', Attr_Description: 'The DDM matrix is in the archive, work on the project it has been completed. For viewing only. Only admin or EIS must manually send it to the Archived status.', showInAttr: 1, showInSearch: 1 },
                { rownumber: 3, Attr_RecordID: 5, Attr_Code: 'Cancelled', Attr_Description: 'The DDM matrix is cancelled and closed for editing.', showInAttr: 1, showInSearch: 1 },
                { rownumber: 4, Attr_RecordID: 3, Attr_Code: 'Awaiting Approval', Attr_Description: 'All disciplines have completed entering roles. Awaiting final EIS approval.', showInAttr: 1, showInSearch: 1 },
            ],
            filteredDataSql: '',
            filtersData: [
                { text: 'Status', width: null, name: 'ReferenceTableFieldPrefix_53001_Attr_Code', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Status', store: null, valueField: null, displayField: null, value: null, editable: true },
                { text: 'Description', width: null, name: 'ReferenceTableFieldPrefix_53001_Attr_Description', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Description', store: null, valueField: null, displayField: null, value: null, editable: true },
            ],
            filtersValueData: '[]',
            isMainCascadDict: false,
            permissions: { addDel: true, modify: true, see: true },
            totalCount: 4,
        },
        ok: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-53002.ts"
/*!*****************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-53002.ts ***!
  \*****************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockDictionaryData53002: () => (/* binding */ mockDictionaryData53002)
/* harmony export */ });
/**
 * Мок GetDictionaryDataForUI для справочника DDM Document Statuses (53002).
 */
const mockDictionaryData53002 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/GetDictionaryDataForUI/53002',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        data: {
            columnData: [
                { text: 'ID', flex: null, width: 40, dataIndex: 'Attr_RecordID', dataIndex_0: 'Attr_RecordID', renderer: null, autoWidth: true, xtype: null, format: null, sortable: null, hidden: false, order: null, type: null, editor: true, IsShowInAttribute: null, AttrValuesDivider: null },
                { text: 'Status', flex: 1, width: null, dataIndex: 'Attr_Code', dataIndex_0: 'Attr_Code', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10001, type: 'String', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { text: 'Description', flex: 1, width: null, dataIndex: 'Attr_Description', dataIndex_0: 'Attr_Description', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10002, type: 'String', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '' },
            ],
            currentPrimaryKey: 'Attr_RecordID',
            DicrionaryGridData: [
                { rownumber: 1, Attr_RecordID: 1, Attr_Code: 'Active', Attr_Description: 'The document is current, included in the DDM matrix and Roles are assigned.', showInAttr: 1, showInSearch: 1 },
                { rownumber: 2, Attr_RecordID: 3, Attr_Code: 'Deleted', Attr_Description: 'Excluded from the current DDM matrix, but stored as an archive record. Does not participate in work processes.', showInAttr: 1, showInSearch: 1 },
                { rownumber: 3, Attr_RecordID: 2, Attr_Code: 'Pending Review', Attr_Description: 'The document has been added, but the role assignment procedure has not yet been completed.', showInAttr: 1, showInSearch: 1 },
            ],
            filtersData: [
                { text: 'Status', width: null, name: 'ReferenceTableFieldPrefix_53002_Attr_Code', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Status', store: null, valueField: null, displayField: null, value: null, editable: true },
                { text: 'Description', width: null, name: 'ReferenceTableFieldPrefix_53002_Attr_Description', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Description', store: null, valueField: null, displayField: null, value: null, editable: true },
            ],
            filtersValueData: '[]',
            isMainCascadDict: false,
            permissions: { addDel: true, modify: true, see: true },
            totalCount: 3,
        },
        ok: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-53003.ts"
/*!*****************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data-53003.ts ***!
  \*****************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockDictionaryData53003: () => (/* binding */ mockDictionaryData53003)
/* harmony export */ });
/**
 * Мок GetDictionaryDataForUI для справочника DDM Roles (53003).
 */
const mockDictionaryData53003 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/GetDictionaryDataForUI/53003',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        data: {
            columnData: [
                { text: 'ID', flex: null, width: 40, dataIndex: 'Attr_RecordID', dataIndex_0: 'Attr_RecordID', renderer: null, autoWidth: true, xtype: null, format: null, sortable: null, hidden: false, order: null, type: null, editor: true, IsShowInAttribute: null, AttrValuesDivider: null },
                { text: 'Role', flex: 1, width: null, dataIndex: 'Attr_Code', dataIndex_0: 'Attr_Code', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10001, type: 'String', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { text: 'Description', flex: 1, width: null, dataIndex: 'Attr_Description', dataIndex_0: 'Attr_Description', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10002, type: 'String', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '' },
            ],
            currentPrimaryKey: 'Attr_RecordID',
            DicrionaryGridData: [
                { rownumber: 1, Attr_RecordID: 1, Attr_Code: 'A', Attr_Description: 'Approver', showInAttr: 1, showInSearch: 1 },
                { rownumber: 2, Attr_RecordID: 3, Attr_Code: 'I', Attr_Description: 'For Information', showInAttr: 1, showInSearch: 1 },
                { rownumber: 3, Attr_RecordID: 2, Attr_Code: 'R', Attr_Description: 'Reviewer', showInAttr: 1, showInSearch: 1 },
            ],
            filtersData: [
                { text: 'Role', width: null, name: 'ReferenceTableFieldPrefix_53003_Attr_Code', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Role', store: null, valueField: null, displayField: null, value: null, editable: true },
                { text: 'Description', width: null, name: 'ReferenceTableFieldPrefix_53003_Attr_Description', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Description', store: null, valueField: null, displayField: null, value: null, editable: true },
            ],
            filtersValueData: '[]',
            isMainCascadDict: false,
            permissions: { addDel: true, modify: true, see: true },
            totalCount: 3,
        },
        ok: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data.ts"
/*!***********************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-dictionary-data.ts ***!
  \***********************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockDictionaryData50010: () => (/* binding */ mockDictionaryData50010)
/* harmony export */ });
/**
 * Реальные данные справочника (GetDictionaryDataForUI) для моков — EDPM Project Names (50010).
 */
const mockDictionaryData50010 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/GetDictionaryDataForUI/50010',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        data: {
            columnData: [
                { text: 'ID', flex: null, width: 40, dataIndex: 'Attr_RecordID', dataIndex_0: 'Attr_RecordID', renderer: null, autoWidth: true, xtype: null, format: null, sortable: null, hidden: false, order: null, type: null, editor: true, IsShowInAttribute: null, AttrValuesDivider: null },
                { text: 'Project', flex: 1, width: null, dataIndex: 'Attr_Description', dataIndex_0: 'Attr_Description', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10001, type: 'String', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { text: 'Closed', flex: 1, width: null, dataIndex: 'Attr_Closed', dataIndex_0: 'Attr_Closed', renderer: null, autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10003, type: 'Integer', editor: true, IsShowInAttribute: 1, AttrValuesDivider: '' },
                { text: 'ProjectRU', flex: 1, width: null, dataIndex: 'Attr_DescriptionRU', dataIndex_0: 'Attr_DescriptionRU', renderer: 'RenderTextAreaFunc', autoWidth: true, xtype: null, format: null, sortable: 1, hidden: false, order: 10003, type: 'String', editor: true, IsShowInAttribute: 0, AttrValuesDivider: ' | ' },
            ],
            currentPrimaryKey: 'Attr_RecordID',
            DicrionaryGridData: [
                { rownumber: 1, Attr_RecordID: 50, Attr_Code: '', Attr_Description: '2020_12_Test_Pilot', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 2, Attr_RecordID: 3, Attr_Code: '', Attr_Description: 'Burial Polygon', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 3, Attr_RecordID: 57, Attr_Code: '', Attr_Description: 'DemenokTest Project', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: 'ТЕСТИРОВОЧНЫЙ', Attr_Closed: '' },
                { rownumber: 4, Attr_RecordID: 23, Attr_Code: '', Attr_Description: 'Detail Design. KOTS Ignition Panels Installation on Horizontal Flares (Correction).', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 5, Attr_RecordID: 22, Attr_Code: '', Attr_Description: 'Detailed Design. "By-Pass Line Between Dehydration Unit and Contactor 5-341-VJ-01 at KPC".', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: 1 },
                { rownumber: 6, Attr_RecordID: 29, Attr_Code: '', Attr_Description: 'EOPS - KPC Trunklines Upgrade. TL-4', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 7, Attr_RecordID: 10, Attr_Code: '', Attr_Description: 'EOPS-KPC Trunklines Upgrade', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 8, Attr_RecordID: 59, Attr_Code: '', Attr_Description: 'Gas Reinjection Well 9892 (GI_11) Hook-Up. KOGCF. WKO', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: 'Рабочий Проект Обвязка и Подключение скважины 9892 (GI_11) КНГКМ. ЗКО', Attr_Closed: '' },
                { rownumber: 9, Attr_RecordID: 45, Attr_Code: '', Attr_Description: 'H&H Project', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 10, Attr_RecordID: 47, Attr_Code: '', Attr_Description: 'Installation of a Continuous Emissions Monitoring System', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 11, Attr_RecordID: 31, Attr_Code: '', Attr_Description: 'Installation of Modular Instrument Air Compressor at Unit 3', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 12, Attr_RecordID: 8, Attr_Code: '', Attr_Description: 'KPC Caustic Pre-Wash System', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 13, Attr_RecordID: 36, Attr_Code: '', Attr_Description: 'KPC KGDBN Project. 26" Pipe Line. Tie Ins into the KOTS Export 28"/14" Lines and 20" Raw Gas Line. Shutdown Scope', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 14, Attr_RecordID: 25, Attr_Code: '', Attr_Description: 'KPC. Installation of New Caustic Neutralization Unit', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 15, Attr_RecordID: 38, Attr_Code: '', Attr_Description: 'New Project', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 16, Attr_RecordID: 55, Attr_Code: 'OT_S', Attr_Description: 'OpenText Support', showInAttr: 1, showInSearch: 0, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 17, Attr_RecordID: 35, Attr_Code: '', Attr_Description: 'Pipeline KPC to Unit 3', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 18, Attr_RecordID: 53, Attr_Code: 'PR07', Attr_Description: 'Project 07', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 19, Attr_RecordID: 1, Attr_Code: 'PR1', Attr_Description: 'Project 1', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 20, Attr_RecordID: 2, Attr_Code: 'PR2', Attr_Description: 'Project 2', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: '', Attr_Closed: '' },
                { rownumber: 21, Attr_RecordID: 99, Attr_Code: 'PR99', Attr_Description: 'Mock project (2 disciplines)', showInAttr: 1, showInSearch: 1, Attr_DescriptionRU: 'Мок-проект (2 дисциплины)', Attr_Closed: '' },
            ],
            filtersData: [
                { text: 'Project', width: null, name: 'ReferenceTableFieldPrefix_50010_Attr_Description', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Project', store: null, valueField: null, displayField: null, value: null, editable: true },
                { text: 'Closed', width: null, name: 'ReferenceTableFieldPrefix_50010_Attr_Closed', autoWidth: true, xtype: 'numberfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'Closed', store: null, valueField: null, displayField: null, value: null, editable: true },
                { text: 'ProjectRU', width: null, name: 'ReferenceTableFieldPrefix_50010_Attr_DescriptionRU', autoWidth: true, xtype: 'textfield', format: null, hidden: false, margin: '0 0 0 5', emptyText: 'ProjectRU', store: null, valueField: null, displayField: null, value: null, editable: true },
            ],
            filtersValueData: '[]',
            isMainCascadDict: false,
            permissions: { addDel: true, modify: true, see: true },
            totalCount: 58,
        },
        ok: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-store.ts"
/*!************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-dictionary-store.ts ***!
  \************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   applyDictionaryDelete: () => (/* binding */ applyDictionaryDelete),
/* harmony export */   applyDictionarySave: () => (/* binding */ applyDictionarySave),
/* harmony export */   getDictionaryDataWithPatches: () => (/* binding */ getDictionaryDataWithPatches)
/* harmony export */ });
/**
 * Мок-стор изменений справочников: при сохранении (saveValue) патчи применяются к строкам.
 * GetDictionaryDataForUI возвращает базовые данные с наложенными патчами — инвалидация кэша
 * даёт актуальные значения в мок-режиме.
 */
/** Патчи по recordId для каждого справочника: dictId -> recordId -> частичная строка */
const dictionaryPatches = new Map();
/** Удалённые записи: dictId -> Set(recordId). При GetDictionaryDataForUI эти строки не возвращаем. */
const dictionaryDeleted = new Map();
/**
 * Применить сохранение записи справочника: сохранить патч по Attr_RecordID.
 * attrs: объект с ключами InternalAttrName (Attr_RecordID, Attr_Discipline, Attr_SharedMail и т.д.).
 */
function applyDictionarySave(dictId, recordId, attrs) {
    let byDict = dictionaryPatches.get(dictId);
    if (!byDict) {
        byDict = new Map();
        dictionaryPatches.set(dictId, byDict);
    }
    const rowPatch = { ...byDict.get(recordId) };
    for (const [key, value] of Object.entries(attrs)) {
        if (value !== undefined && value !== null) {
            rowPatch[key] = value;
        }
    }
    rowPatch.Attr_RecordID = recordId;
    byDict.set(recordId, rowPatch);
    const deletedSet = dictionaryDeleted.get(dictId);
    if (deletedSet)
        deletedSet.delete(recordId);
}
/**
 * Отметить запись справочника как удалённую (мок DeleteRecord).
 */
function applyDictionaryDelete(dictId, recordId) {
    let set = dictionaryDeleted.get(dictId);
    if (!set) {
        set = new Set();
        dictionaryDeleted.set(dictId, set);
    }
    set.add(recordId);
    dictionaryPatches.get(dictId)?.delete(recordId);
}
/**
 * Вернуть данные справочника с применёнными патчами: строки в DicrionaryGridData
 * мержатся с патчами по Attr_RecordID.
 */
function getDictionaryDataWithPatches(dictId, base) {
    const patches = dictionaryPatches.get(dictId);
    if (!patches || patches.size === 0) {
        return base;
    }
    const data = base.results?.data;
    if (!data?.DicrionaryGridData) {
        return base;
    }
    const deletedSet = dictionaryDeleted.get(dictId);
    let rows = data.DicrionaryGridData;
    if (deletedSet?.size) {
        rows = rows.filter((row) => !deletedSet.has(Number(row.Attr_RecordID)));
    }
    const patchedRows = rows.map((row) => {
        const recordId = row.Attr_RecordID;
        if (recordId == null)
            return row;
        const patch = patches.get(Number(recordId));
        if (!patch)
            return row;
        return { ...row, ...patch };
    });
    // Добавить новые строки (патчи с recordId, которых нет в базе и не удалены)
    const existingIds = new Set(rows.map((r) => Number(r.Attr_RecordID)));
    for (const [recordId, patch] of patches) {
        if (existingIds.has(recordId) || deletedSet?.has(recordId))
            continue;
        const maxRownumber = Math.max(0, ...patchedRows.map((r) => r.rownumber ?? 0));
        patchedRows.push({
            rownumber: maxRownumber + 1,
            Attr_RecordID: recordId,
            showInAttr: 1,
            showInSearch: 1,
            ...patch,
        });
    }
    return {
        ...base,
        results: {
            ...base.results,
            data: {
                ...data,
                DicrionaryGridData: patchedRows,
                totalCount: patchedRows.length,
            },
        },
    };
}


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-form-schema-50004.ts"
/*!*************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-form-schema-50004.ts ***!
  \*************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockFormSchema50004: () => (/* binding */ mockFormSchema50004)
/* harmony export */ });
/**
 * Мок getDictionaryFieldsForUI для справочника EDPM Purchase Orders (50004).
 */
const mockFormSchema50004 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/getDictionaryFieldsForUI',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        attrsStructure: [
            { DisplayAttrName: '...', ID: null, DictId: null, InternalAttrName: null, InternalDataType: null, DisplayOrder: null, IsRequired: null, IsFiltering: null, IsShowInTable: null, IsShowInChoice: null, IsShowInAttribute: null, AttrDisplayType: null, AttrValuesDivider: null, IsOrdering: null, IsAPrimaryKey: null, refDictId: null, refSubtypeId: null, IsShowInFacet: null, SortOrder: null, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'ID', ID: 50012, DictId: 50004, InternalAttrName: 'Attr_RecordID', InternalDataType: 'Integer', DisplayOrder: 0, IsRequired: 0, IsFiltering: 0, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 1, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Code', ID: 50013, DictId: 50004, InternalAttrName: 'Attr_Code', InternalDataType: 'String', DisplayOrder: 1, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Contractor', ID: 50053, DictId: 50004, InternalAttrName: 'Attr_Description', InternalDataType: 'DictRef', DisplayOrder: 2, IsRequired: 1, IsFiltering: 0, IsShowInTable: 1, IsShowInChoice: 0, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: '|', IsOrdering: 0, IsAPrimaryKey: 0, refDictId: 50011, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 500040, DateFormat: 'null', RootRef: null },
            { DisplayAttrName: 'Closed', ID: 50201, DictId: 50004, InternalAttrName: 'Attr_Closed', InternalDataType: 'Integer', DisplayOrder: 3, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: -1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Criticality', ID: 50042, DictId: 50004, InternalAttrName: 'Attr_Criticality', InternalDataType: 'String', DisplayOrder: 3, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '-', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
        ],
        attrsValue: { showInAttr: 0, showInSearch: 0 },
        OK: true,
        refAttrsStructure: [
            { DisplayAttrName: '...', ID: null, DictId: null, InternalAttrName: null, InternalDataType: null, DisplayOrder: null, IsRequired: null, IsFiltering: null, IsShowInTable: null, IsShowInChoice: null, IsShowInAttribute: null, AttrDisplayType: null, AttrValuesDivider: null, IsOrdering: null, IsAPrimaryKey: null, refDictId: null, refSubtypeId: null, IsShowInFacet: null, SortOrder: null, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'ID', ID: 50012, DictId: 50004, InternalAttrName: 'Attr_RecordID', InternalDataType: 'Integer', DisplayOrder: 0, IsRequired: 0, IsFiltering: 0, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 1, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Code', ID: 50013, DictId: 50004, InternalAttrName: 'Attr_Code', InternalDataType: 'String', DisplayOrder: 1, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Contractor', ID: 50053, DictId: 50004, InternalAttrName: 'Attr_Description', InternalDataType: 'DictRef', DisplayOrder: 2, IsRequired: 1, IsFiltering: 0, IsShowInTable: 1, IsShowInChoice: 0, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: '|', IsOrdering: 0, IsAPrimaryKey: 0, refDictId: 50011, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 500040, DateFormat: 'null', RootRef: null },
            { DisplayAttrName: 'Closed', ID: 50201, DictId: 50004, InternalAttrName: 'Attr_Closed', InternalDataType: 'Integer', DisplayOrder: 3, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: -1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Criticality', ID: 50042, DictId: 50004, InternalAttrName: 'Attr_Criticality', InternalDataType: 'String', DisplayOrder: 3, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '-', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
        ],
        refDictID: [50011],
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-form-schema-50008.ts"
/*!*************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-form-schema-50008.ts ***!
  \*************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockFormSchema50008: () => (/* binding */ mockFormSchema50008)
/* harmony export */ });
/**
 * Мок getDictionaryFieldsForUI для справочника EDPM Discipline Engineers (50008).
 */
const mockFormSchema50008 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/getDictionaryFieldsForUI',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        attrsStructure: [
            { DisplayAttrName: '...', ID: null, DictId: null, InternalAttrName: null, InternalDataType: null, DisplayOrder: null, IsRequired: null, IsFiltering: null, IsShowInTable: null, IsShowInChoice: null, IsShowInAttribute: null, AttrDisplayType: null, AttrValuesDivider: null, IsOrdering: null, IsAPrimaryKey: null, refDictId: null, refSubtypeId: null, IsShowInFacet: null, SortOrder: null, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'ID', ID: 50080, DictId: 50008, InternalAttrName: 'Attr_RecordID', InternalDataType: 'Integer', DisplayOrder: 0, IsRequired: 0, IsFiltering: 0, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 1, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Discipline', ID: 50081, DictId: 50008, InternalAttrName: 'Attr_Discipline', InternalDataType: 'String', DisplayOrder: 1, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10001, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Engineer Logins', ID: 50082, DictId: 50008, InternalAttrName: 'Attr_Engineers', InternalDataType: 'String', DisplayOrder: 2, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '-', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10002, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Shared Email', ID: 50083, DictId: 50008, InternalAttrName: 'Attr_SharedMail', InternalDataType: 'String', DisplayOrder: 3, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '-', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10003, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Lead', ID: 50084, DictId: 50008, InternalAttrName: 'Attr_LeadID', InternalDataType: 'Integer', DisplayOrder: 4, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10004, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Group ID', ID: 50085, DictId: 50008, InternalAttrName: 'Attr_GroupID', InternalDataType: 'Integer', DisplayOrder: 5, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10005, DateFormat: null, RootRef: null },
        ],
        attrsValue: { showInAttr: 0, showInSearch: 0 },
        OK: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-form-schema-50011.ts"
/*!*************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-form-schema-50011.ts ***!
  \*************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockFormSchema50011: () => (/* binding */ mockFormSchema50011)
/* harmony export */ });
/**
 * Мок getDictionaryFieldsForUI для справочника EDPM Supplier Names (50011).
 */
const mockFormSchema50011 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/getDictionaryFieldsForUI',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        attrsStructure: [
            { DisplayAttrName: '...', ID: null, DictId: null, InternalAttrName: null, InternalDataType: null, DisplayOrder: null, IsRequired: null, IsFiltering: null, IsShowInTable: null, IsShowInChoice: null, IsShowInAttribute: null, AttrDisplayType: null, AttrValuesDivider: null, IsOrdering: null, IsAPrimaryKey: null, refDictId: null, refSubtypeId: null, IsShowInFacet: null, SortOrder: null, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'ID', ID: 50038, DictId: 50011, InternalAttrName: 'Attr_RecordID', InternalDataType: 'Integer', DisplayOrder: 0, IsRequired: 0, IsFiltering: 0, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 1, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Location', ID: 50115, DictId: 50011, InternalAttrName: 'Attr_Location', InternalDataType: 'String', DisplayOrder: 0, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 0, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10001, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Location Rus', ID: 50116, DictId: 50011, InternalAttrName: 'Attr_LocationRUS', InternalDataType: 'String', DisplayOrder: 0, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 0, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10001, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Contractor', ID: 50040, DictId: 50011, InternalAttrName: 'Attr_Description', InternalDataType: 'String', DisplayOrder: 1, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Attr_Code', ID: 50039, DictId: 50011, InternalAttrName: 'Attr_Code', InternalDataType: 'String', DisplayOrder: 2, IsRequired: 0, IsFiltering: 0, IsShowInTable: 0, IsShowInChoice: 0, IsShowInAttribute: 0, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 0, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
        ],
        attrsValue: { showInAttr: 0, showInSearch: 0 },
        OK: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-form-schema-53001.ts"
/*!*************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-form-schema-53001.ts ***!
  \*************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockFormSchema53001: () => (/* binding */ mockFormSchema53001)
/* harmony export */ });
/**
 * Мок getDictionaryFieldsForUI для справочника DDM Matrix statuses (53001).
 * Структура соответствует реальному ответу API (ID 53000, 53001, 53002).
 */
const mockFormSchema53001 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/getDictionaryFieldsForUI',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        attrsStructure: [
            { DisplayAttrName: '...', ID: null, DictId: null, InternalAttrName: null, InternalDataType: null, DisplayOrder: null, IsRequired: null, IsFiltering: null, IsShowInTable: null, IsShowInChoice: null, IsShowInAttribute: null, AttrDisplayType: null, AttrValuesDivider: null, IsOrdering: null, IsAPrimaryKey: null, refDictId: null, refSubtypeId: null, IsShowInFacet: null, SortOrder: null, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'ID', ID: 53000, DictId: 53001, InternalAttrName: 'Attr_RecordID', InternalDataType: 'Integer', DisplayOrder: 0, IsRequired: 0, IsFiltering: 0, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 1, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Status', ID: 53001, DictId: 53001, InternalAttrName: 'Attr_Code', InternalDataType: 'String', DisplayOrder: 1, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Description', ID: 53002, DictId: 53001, InternalAttrName: 'Attr_Description', InternalDataType: 'String', DisplayOrder: 2, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
        ],
        attrsValue: { showInAttr: 0, showInSearch: 0 },
        OK: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-form-schema-53002.ts"
/*!*************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-form-schema-53002.ts ***!
  \*************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockFormSchema53002: () => (/* binding */ mockFormSchema53002)
/* harmony export */ });
/**
 * Мок getDictionaryFieldsForUI для справочника DDM Document Statuses (53002).
 */
const mockFormSchema53002 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/getDictionaryFieldsForUI',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        attrsStructure: [
            { DisplayAttrName: '...', ID: null, DictId: null, InternalAttrName: null, InternalDataType: null, DisplayOrder: null, IsRequired: null, IsFiltering: null, IsShowInTable: null, IsShowInChoice: null, IsShowInAttribute: null, AttrDisplayType: null, AttrValuesDivider: null, IsOrdering: null, IsAPrimaryKey: null, refDictId: null, refSubtypeId: null, IsShowInFacet: null, SortOrder: null, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'ID', ID: 53003, DictId: 53002, InternalAttrName: 'Attr_RecordID', InternalDataType: 'Integer', DisplayOrder: 0, IsRequired: 0, IsFiltering: 0, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 1, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Status', ID: 53004, DictId: 53002, InternalAttrName: 'Attr_Code', InternalDataType: 'String', DisplayOrder: 1, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Description', ID: 53005, DictId: 53002, InternalAttrName: 'Attr_Description', InternalDataType: 'String', DisplayOrder: 2, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
        ],
        attrsValue: { showInAttr: 0, showInSearch: 0 },
        OK: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-form-schema-53003.ts"
/*!*************************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-form-schema-53003.ts ***!
  \*************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockFormSchema53003: () => (/* binding */ mockFormSchema53003)
/* harmony export */ });
/**
 * Мок getDictionaryFieldsForUI для справочника DDM Roles (53003).
 */
const mockFormSchema53003 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/getDictionaryFieldsForUI',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        attrsStructure: [
            { DisplayAttrName: '...', ID: null, DictId: null, InternalAttrName: null, InternalDataType: null, DisplayOrder: null, IsRequired: null, IsFiltering: null, IsShowInTable: null, IsShowInChoice: null, IsShowInAttribute: null, AttrDisplayType: null, AttrValuesDivider: null, IsOrdering: null, IsAPrimaryKey: null, refDictId: null, refSubtypeId: null, IsShowInFacet: null, SortOrder: null, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'ID', ID: 53006, DictId: 53003, InternalAttrName: 'Attr_RecordID', InternalDataType: 'Integer', DisplayOrder: 0, IsRequired: 0, IsFiltering: 0, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 1, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Role', ID: 53007, DictId: 53003, InternalAttrName: 'Attr_Code', InternalDataType: 'String', DisplayOrder: 1, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Description', ID: 53008, DictId: 53003, InternalAttrName: 'Attr_Description', InternalDataType: 'String', DisplayOrder: 2, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
        ],
        attrsValue: { showInAttr: 0, showInSearch: 0 },
        OK: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/dictionaries-mocks/mock-form-schema.ts"
/*!*******************************************************************!*\
  !*** ./src/api-mocks/data/dictionaries-mocks/mock-form-schema.ts ***!
  \*******************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mockFormSchema50010: () => (/* binding */ mockFormSchema50010)
/* harmony export */ });
/**
 * Реальные данные схемы полей формы (getDictionaryFieldsForUI) для моков — EDPM Project Names (50010).
 */
const mockFormSchema50010 = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/kpodictionaries/getDictionaryFieldsForUI',
                method: 'POST',
                name: '',
            },
        },
    },
    results: {
        attrsStructure: [
            { DisplayAttrName: '...', ID: null, DictId: null, InternalAttrName: null, InternalDataType: null, DisplayOrder: null, IsRequired: null, IsFiltering: null, IsShowInTable: null, IsShowInChoice: null, IsShowInAttribute: null, AttrDisplayType: null, AttrValuesDivider: null, IsOrdering: null, IsAPrimaryKey: null, refDictId: null, refSubtypeId: null, IsShowInFacet: null, SortOrder: null, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'ID', ID: 50035, DictId: 50010, InternalAttrName: 'Attr_RecordID', InternalDataType: 'Integer', DisplayOrder: 0, IsRequired: 0, IsFiltering: 0, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 1, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Project', ID: 50037, DictId: 50010, InternalAttrName: 'Attr_Description', InternalDataType: 'String', DisplayOrder: 1, IsRequired: 1, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Code', ID: 50036, DictId: 50010, InternalAttrName: 'Attr_Code', InternalDataType: 'String', DisplayOrder: 2, IsRequired: 0, IsFiltering: 0, IsShowInTable: 0, IsShowInChoice: 0, IsShowInAttribute: 0, AttrDisplayType: 1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'Closed', ID: 50202, DictId: 50010, InternalAttrName: 'Attr_Closed', InternalDataType: 'Integer', DisplayOrder: 3, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 1, IsShowInAttribute: 1, AttrDisplayType: -1, AttrValuesDivider: '', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 0, SortOrder: 10000, DateFormat: null, RootRef: null },
            { DisplayAttrName: 'ProjectRU', ID: 51817, DictId: 50010, InternalAttrName: 'Attr_DescriptionRU', InternalDataType: 'String', DisplayOrder: 3, IsRequired: 0, IsFiltering: 1, IsShowInTable: 1, IsShowInChoice: 0, IsShowInAttribute: 0, AttrDisplayType: 0, AttrValuesDivider: ' | ', IsOrdering: 1, IsAPrimaryKey: 0, refDictId: null, refSubtypeId: null, IsShowInFacet: 1, SortOrder: 500100, DateFormat: '', RootRef: null },
        ],
        attrsValue: { showInAttr: 0, showInSearch: 0 },
        OK: true,
    },
};


/***/ },

/***/ "./src/api-mocks/data/engineer-replace-mock-data.ts"
/*!**********************************************************!*\
  !*** ./src/api-mocks/data/engineer-replace-mock-data.ts ***!
  \**********************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   getMockEngineerProjectsForReplace: () => (/* binding */ getMockEngineerProjectsForReplace),
/* harmony export */   replaceMockEngineerInProjects: () => (/* binding */ replaceMockEngineerInProjects)
/* harmony export */ });
/* harmony import */ var _user_mock_data__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./user-mock-data */ "./src/api-mocks/data/user-mock-data.ts");

let engineerAssignments = [
    {
        ProjectID: 76,
        ProjectCode: '1',
        ProjectName: 'Test_17.04_1',
        DisciplineID: 82,
        DisciplineName: 'DCC8',
        DisciplineProjectID: 62,
        UserID: 10,
        UserName: 'Sdyko G',
    },
    {
        ProjectID: 71,
        ProjectCode: '02',
        ProjectName: 'TEST148_2',
        DisciplineID: 82,
        DisciplineName: 'DCC8',
        DisciplineProjectID: 56,
        UserID: 10,
        UserName: 'Sdyko G',
    },
    {
        ProjectID: 80,
        ProjectCode: '3',
        ProjectName: 'tst_2004_3',
        DisciplineID: 82,
        DisciplineName: 'DCC8',
        DisciplineProjectID: 72,
        UserID: 10,
        UserName: 'Sdyko G',
    },
];
function getMockEngineerProjectsForReplace(userId) {
    return engineerAssignments.filter((item) => item.UserID === userId);
}
function replaceMockEngineerInProjects(items) {
    for (const item of items) {
        const exists = engineerAssignments.some((assignment) => assignment.ProjectID === item.ProjectID &&
            assignment.DisciplineID === item.DisciplineID &&
            assignment.UserID === item.PreviousUserID);
        if (!exists) {
            throw new Error(`Previous user ${item.PreviousUserID} is not assigned to discipline ${item.DisciplineID} in project ${item.ProjectID}`);
        }
    }
    for (const item of items) {
        const previous = engineerAssignments.find((assignment) => assignment.ProjectID === item.ProjectID &&
            assignment.DisciplineID === item.DisciplineID &&
            assignment.UserID === item.PreviousUserID);
        engineerAssignments = engineerAssignments.filter((assignment) => !(assignment.ProjectID === item.ProjectID &&
            assignment.DisciplineID === item.DisciplineID &&
            assignment.UserID === item.PreviousUserID));
        if (item.NewUserID != null) {
            const user = (0,_user_mock_data__WEBPACK_IMPORTED_MODULE_0__.getMockUserById)(item.NewUserID);
            engineerAssignments.push({
                ProjectID: item.ProjectID,
                ProjectCode: previous?.ProjectCode ?? String(item.ProjectID),
                ProjectName: previous?.ProjectName ?? `Project ${item.ProjectID}`,
                DisciplineID: item.DisciplineID,
                DisciplineName: previous?.DisciplineName ?? `Discipline ${item.DisciplineID}`,
                DisciplineProjectID: previous?.DisciplineProjectID ?? Number(`${item.ProjectID}${item.DisciplineID}`),
                UserID: item.NewUserID,
                UserName: user.display_name || user.name || `User ${item.NewUserID}`,
            });
        }
    }
    return items;
}


/***/ },

/***/ "./src/api-mocks/data/group-mock-data.ts"
/*!***********************************************!*\
  !*** ./src/api-mocks/data/group-mock-data.ts ***!
  \***********************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   getMockGroupById: () => (/* binding */ getMockGroupById),
/* harmony export */   mockGroupsList: () => (/* binding */ mockGroupsList)
/* harmony export */ });
/**
 * Мок-данные для списка групп (dev / mock).
 * При появлении API справочника групп — заменить на useQuery к API.
 */
const mockGroupsList = [
    { id: 1001, name: 'PED : EDPM Administrators' },
    { id: 1002, name: 'PED : EDPM DCC' },
    { id: 1003, name: 'PED : EDPM Reviewers' },
    { id: 1004, name: 'PED: EDPM Approvers' },
    { id: 1, name: 'Civil25' },
    { id: 2, name: 'Civil20' },
    { id: 3, name: 'Piping10' },
    { id: 4, name: 'Electrical15' },
];
/** Для mock getGroupById: вернуть группу из списка или заглушку по id. */
function getMockGroupById(groupId) {
    const found = mockGroupsList.find((g) => g.id === groupId);
    if (found)
        return found;
    return { id: groupId, name: `Group ${groupId}` };
}


/***/ },

/***/ "./src/api-mocks/data/matrix-mock-data.ts"
/*!************************************************!*\
  !*** ./src/api-mocks/data/matrix-mock-data.ts ***!
  \************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   MOCK_DISCIPLINE_RECORDS: () => (/* binding */ MOCK_DISCIPLINE_RECORDS),
/* harmony export */   addMockDisciplineSettings: () => (/* binding */ addMockDisciplineSettings),
/* harmony export */   getContractNumberOverride: () => (/* binding */ getContractNumberOverride),
/* harmony export */   getContractorNameOverride: () => (/* binding */ getContractorNameOverride),
/* harmony export */   getDisciplineOverride: () => (/* binding */ getDisciplineOverride),
/* harmony export */   getMockDisciplineRecordById: () => (/* binding */ getMockDisciplineRecordById),
/* harmony export */   getMockDisciplinesExtendedByProject: () => (/* binding */ getMockDisciplinesExtendedByProject),
/* harmony export */   getMockDisciplinesExtendedList: () => (/* binding */ getMockDisciplinesExtendedList),
/* harmony export */   getMockGetMatrixDataApiResponse: () => (/* binding */ getMockGetMatrixDataApiResponse),
/* harmony export */   getMockMatrixFromCreatePayload: () => (/* binding */ getMockMatrixFromCreatePayload),
/* harmony export */   getMockMatrixListResponseWithOverrides: () => (/* binding */ getMockMatrixListResponseWithOverrides),
/* harmony export */   getMockMatrixResponse: () => (/* binding */ getMockMatrixResponse),
/* harmony export */   getProjectNameOverride: () => (/* binding */ getProjectNameOverride),
/* harmony export */   mockMatrixListResponse: () => (/* binding */ mockMatrixListResponse),
/* harmony export */   removeMockDisciplineSettings: () => (/* binding */ removeMockDisciplineSettings),
/* harmony export */   setContractNumberOverride: () => (/* binding */ setContractNumberOverride),
/* harmony export */   setContractorNameOverride: () => (/* binding */ setContractorNameOverride),
/* harmony export */   setDisciplineOverride: () => (/* binding */ setDisciplineOverride),
/* harmony export */   setMockMatrixStatus: () => (/* binding */ setMockMatrixStatus),
/* harmony export */   setProjectNameOverride: () => (/* binding */ setProjectNameOverride)
/* harmony export */ });
/* harmony import */ var _entities_matrix_lib_constants__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! @entities/matrix/lib/constants */ "./src/entities/matrix/lib/constants.ts");
/* harmony import */ var _entities_matrix_api_mappers__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @entities/matrix/api/mappers */ "./src/entities/matrix/api/mappers.ts");
/**
 * Мок-данные для API матрицы (dev / mock-режим).
 * Проекты, контрагенты и контракты согласованы с моками справочников.
 * Дисциплины — из справочника EDPM Discipline Engineers (50008, mock-dictionary-data-50008).
 */
/** Нормализация results (массив или { data }) в массив для моков */
function getResultsArray(results) {
    return Array.isArray(results) ? results : results.data;
}


const MOCK_DISCIPLINE_RECORDS = [
    { id: 153, name: 'AAAAAAAAAAAAAAA', email: 'SSSS@AAA.AA', engineers: 'AAAA' },
    { id: 135, name: 'Central Maintenance Team', email: 'CMMSLEng@kpo.kz', engineers: 'LukyaA;BaktyR' },
    { id: 78, name: 'DCC1', email: '', engineers: 'KalenT', groupId: 1 },
    { id: 85, name: 'DCC10', email: 'LeonoE@kpo.kz', engineers: 'LeonoE', groupId: 2 },
    { id: 86, name: 'DCC11', email: 'KabakN@kpo.kz', engineers: 'KabakN', groupId: 2 },
    { id: 87, name: 'DCC12', email: 'BaktyAk@kpo.kz', engineers: 'GagarI', groupId: 1 },
    { id: 35, name: 'DCC15', email: '', engineers: 'KalenT' },
    { id: 36, name: 'DCC2', email: '', engineers: 'GagarI' },
    { id: 77, name: 'DCC4', email: 'Test4@kpo.kz', engineers: 'Test4' },
    { id: 79, name: 'DCC5', email: 'Test5@kpo.kz', engineers: 'Test5' },
    { id: 80, name: 'DCC6', email: 'Test6@kpo.kz', engineers: 'Test6' },
    { id: 81, name: 'DCC7', email: '', engineers: 'LyubcA' },
    { id: 82, name: 'DCC8', email: '', engineers: 'AllagL;GagarI' },
    { id: 84, name: 'DCC9', email: 'GarmaT@kpo.kz', engineers: 'GarmaT' },
    { id: 151, name: 'Discipline 1', email: '', engineers: 'test' },
    { id: 142, name: 'Discipline 2', email: '', engineers: 'Test2' },
    { id: 143, name: 'Discipline 3', email: '', engineers: 'DemenAl' },
    { id: 144, name: 'Discipline 4', email: 'Test4@kpo.kz', engineers: 'Test4' },
    { id: 145, name: 'Discipline 5', email: 'Test5@kpo.kz', engineers: 'Test2' },
    { id: 152, name: 'Discipline 6', email: '', engineers: 'test' },
    { id: 201, name: 'Discipline 7', email: '', engineers: '' },
    { id: 202, name: 'Discipline 8', email: '', engineers: '' },
    { id: 203, name: 'Discipline 9', email: '', engineers: '' },
    { id: 204, name: 'Discipline 10', email: '', engineers: '' },
    { id: 205, name: 'Discipline 11', email: '', engineers: '' },
    { id: 206, name: 'Discipline 12', email: '', engineers: '' },
    { id: 207, name: 'Discipline 13', email: '', engineers: '' },
    { id: 208, name: 'Discipline 14', email: '', engineers: '' },
    { id: 209, name: 'Discipline 15', email: '', engineers: '' },
    { id: 210, name: 'Discipline 16', email: '', engineers: '' },
    { id: 211, name: 'Discipline 17', email: '', engineers: '' },
    { id: 212, name: 'Discipline 18', email: '', engineers: '' },
    { id: 213, name: 'Discipline 19', email: '', engineers: '' },
    { id: 214, name: 'Discipline 20', email: '', engineers: '' },
    { id: 215, name: 'Discipline 21', email: '', engineers: '' },
    { id: 216, name: 'Discipline 22', email: '', engineers: '' },
    { id: 217, name: 'Discipline 23', email: '', engineers: '' },
    { id: 218, name: 'Discipline 24', email: '', engineers: '' },
    { id: 219, name: 'Discipline 25', email: '', engineers: '' },
    { id: 220, name: 'Discipline 26', email: '', engineers: '' },
    { id: 221, name: 'Discipline 27', email: '', engineers: '' },
    { id: 222, name: 'Discipline 28', email: '', engineers: '' },
    { id: 223, name: 'Discipline 29', email: '', engineers: '' },
    { id: 224, name: 'Discipline 30', email: '', engineers: '' },
    { id: 225, name: 'Discipline 31', email: '', engineers: '' },
    { id: 226, name: 'Discipline 32', email: '', engineers: '' },
    { id: 227, name: 'Discipline 33', email: '', engineers: '' },
    { id: 228, name: 'Discipline 34', email: '', engineers: '' },
    { id: 229, name: 'Discipline 35', email: '', engineers: '' },
    { id: 230, name: 'Discipline 36', email: '', engineers: '' },
    { id: 231, name: 'Discipline 37', email: '', engineers: '' },
    { id: 232, name: 'Discipline 38', email: '', engineers: '' },
    { id: 233, name: 'Discipline 39', email: '', engineers: '' },
    { id: 234, name: 'Discipline 40', email: '', engineers: '' },
];
/** Референсы дисциплин (из MOCK_DISCIPLINE_RECORDS) */
const MOCK_DISCIPLINES = MOCK_DISCIPLINE_RECORDS.map((r) => ({ id: r.id, name: r.name }));
/** Базовая запись дисциплины по id (из единого источника). */
function getMockDisciplineRecordById(id) {
    return MOCK_DISCIPLINE_RECORDS.find((r) => r.id === id);
}
/** Переопределения дисциплины (имя, email, engineers). Двусторонняя связь на уровне моков: редактирование в справочнике 50008 и в настройках дисциплин (DDM) синхронизируется через этот стор. */
const disciplineOverrides = new Map();
function setDisciplineOverride(disciplineId, patch) {
    const current = disciplineOverrides.get(disciplineId) ?? {};
    disciplineOverrides.set(disciplineId, { ...current, ...patch });
}
function getDisciplineOverride(disciplineId) {
    return disciplineOverrides.get(disciplineId);
}
/** Дисциплины с учётом overrides (для матриц и DDM списка). */
function getMockDisciplinesWithOverrides() {
    return MOCK_DISCIPLINES.map((d) => {
        const over = getDisciplineOverride(d.id);
        const name = over?.name ?? d.name;
        return { id: d.id, name };
    });
}
/** Референсы проектов (из моков справочника EDPM Project Names 50010) */
const MOCK_PROJECTS = [
    { id: 1, name: 'Project 1' },
    { id: 2, name: 'Project 2' },
    { id: 8, name: 'KPC Caustic Pre-Wash System' },
    { id: 10, name: 'EOPS-KPC Trunklines Upgrade' },
    { id: 36, name: 'KPC KGDBN Project. 26" Pipe Line. Tie Ins' },
    { id: 99, name: 'Mock project (2 disciplines)' },
];
/** Референсы контрагентов (из моков справочника EDPM Supplier Names 50011) */
const MOCK_CONTRACTORS = [
    { id: 1, name: 'Supplier 1' },
    { id: 2, name: 'Supplier 2' },
    { id: 13, name: 'Tecninco LLP / Caspy Eng. LLP' },
    { id: 8, name: 'AKSAIGASPROJECT LLP' },
    { id: 26, name: 'Fluor KZ INC KZ Branch and Branch of KMG Engineering LLP' },
];
/** Референсы контрактов (из моков справочника EDPM Purchase Orders 50004) */
const MOCK_CONTRACTS = [
    { id: 1, number: 'AP/D/16/0320' },
    { id: 2, number: 'AP/D/08/2717' },
    { id: 10, number: 'AP/D/19/0789' },
    { id: 3, number: 'AP/D/16/0583' },
    { id: 26, number: 'AP/D/19/0954' },
];
/** Переопределения названий проектов/контрагентов/контрактов при сохранении справочников 50010, 50011, 50004. Список матриц и детали матриц подставляют их при refetch. */
const projectNameOverrides = new Map();
const contractorNameOverrides = new Map();
const contractNumberOverrides = new Map();
function setProjectNameOverride(projectId, name) {
    projectNameOverrides.set(projectId, name);
}
function getProjectNameOverride(projectId) {
    return projectNameOverrides.get(projectId);
}
function setContractorNameOverride(contractorId, name) {
    contractorNameOverrides.set(contractorId, name);
}
function getContractorNameOverride(contractorId) {
    return contractorNameOverrides.get(contractorId);
}
function setContractNumberOverride(contractId, number) {
    contractNumberOverrides.set(contractId, number);
}
function getContractNumberOverride(contractId) {
    return contractNumberOverrides.get(contractId);
}
const STATUS_DESCRIPTIONS = {
    Draft: 'The DDM matrix has been created but has not yet been launched into the process or the filling step without engineers has not been completed. Editing is available.',
    'In Progress': 'The DDM matrix is in the filling or review process.',
    'Awaiting Approval': 'The DDM matrix is pending approval.',
    Approved: 'The DDM matrix has been approved.',
};
/** Один элемент списка GetMatrixList в формате API (сырой) */
function rawMatrixListItem(ddmId, project, contractor, contract, status, hasRunningWf, date, updateDate) {
    return {
        AuthorID: 1000,
        AuthorName: 'Admin',
        ContractCode: contract.number,
        ContractID: contract.id,
        ContractName: null,
        ContractorCode: 'S' + contractor.id,
        ContractorID: contractor.id,
        ContractorName: contractor.name,
        Date: date,
        DDMID: ddmId,
        ProjectCode: 'PR' + project.id,
        ProjectID: project.id,
        ProjectName: project.name,
        Status: status,
        StatusDescription: STATUS_DESCRIPTIONS[status] ?? status,
        StatusID: 1,
        HasRunningWf: hasRunningWf,
        UpdateDate: updateDate,
    };
}
/** Мок ответа GetMatrixList — формат API: links + results[] (сырые элементы) */
const mockMatrixListResponse = {
    links: {
        data: {
            self: {
                body: '',
                content_type: '',
                href: '/api/v2/ddm/GetMatrixList',
                method: 'GET',
                name: '',
            },
        },
    },
    results: [
        rawMatrixListItem(1, MOCK_PROJECTS[0], MOCK_CONTRACTORS[0], MOCK_CONTRACTS[0], 'Draft', 0, '2024-01-15T10:00:00Z', '2024-01-15T10:00:00Z'),
        rawMatrixListItem(2, MOCK_PROJECTS[1], MOCK_CONTRACTORS[2], MOCK_CONTRACTS[1], 'In Progress', 1, '2024-02-01T14:30:00Z', '2024-02-01T14:30:00Z'),
        rawMatrixListItem(3, MOCK_PROJECTS[2], MOCK_CONTRACTORS[3], MOCK_CONTRACTS[2], 'Awaiting Approval', 0, '2024-02-10T09:15:00Z', '2024-02-10T09:15:00Z'),
        rawMatrixListItem(4, MOCK_PROJECTS[3], MOCK_CONTRACTORS[4], MOCK_CONTRACTS[3], 'Approved', 0, '2024-01-20T11:00:00Z', '2024-01-20T11:00:00Z'),
        rawMatrixListItem(5, MOCK_PROJECTS[4], MOCK_CONTRACTORS[2], MOCK_CONTRACTS[4], 'Draft', 0, '2024-03-05T08:45:00Z', '2024-03-05T08:45:00Z'),
        rawMatrixListItem(6, MOCK_PROJECTS[5], MOCK_CONTRACTORS[0], MOCK_CONTRACTS[0], 'Draft', 0, '2024-03-10T12:00:00Z', '2024-03-10T12:00:00Z'),
        rawMatrixListItem(7, MOCK_PROJECTS[0], MOCK_CONTRACTORS[1], MOCK_CONTRACTS[1], 'Draft', 0, '2024-03-20T10:00:00Z', '2024-03-20T10:00:00Z'),
    ],
};
/** Список матриц с подставленными переопределениями проектов/контрагентов/контрактов (после сохранения справочников 50010, 50011, 50004). */
function getMockMatrixListResponseWithOverrides() {
    const rawList = Array.isArray(mockMatrixListResponse.results)
        ? mockMatrixListResponse.results
        : mockMatrixListResponse.results.data ?? [];
    const results = rawList.map((m) => ({
        ...m,
        ProjectName: getProjectNameOverride(m.ProjectID) ?? m.ProjectName,
        ContractorName: getContractorNameOverride(m.ContractorID) ?? m.ContractorName,
        ContractCode: getContractNumberOverride(m.ContractID) ?? m.ContractCode,
    }));
    return { ...mockMatrixListResponse, results };
}
/** Обновить статус матрицы в мок-сторе (для RunWF и последующего GetMatrixData). */
function setMockMatrixStatus(ddmId, status) {
    const rawList = getResultsArray(mockMatrixListResponse.results);
    const idx = rawList.findIndex((m) => m.DDMID === ddmId);
    if (idx < 0)
        return;
    const current = rawList[idx];
    const next = {
        ...current,
        Status: status,
        StatusDescription: STATUS_DESCRIPTIONS[status] ?? status,
        UpdateDate: new Date().toISOString(),
    };
    rawList[idx] = next;
}
/** Все id дисциплин из MOCK_DISCIPLINES (порядка 40) — для объёмных матриц */
const ALL_MOCK_DISCIPLINE_IDS = MOCK_DISCIPLINES.map((d) => d.id);
/** DDMID → disciplineIds для getMockMatrixResponse (в каждой матрице ~30–40 дисциплин; матрица 6 — только 2 дисциплины) */
const MOCK_DDM_DISCIPLINE_IDS = {
    1: ALL_MOCK_DISCIPLINE_IDS,
    2: ALL_MOCK_DISCIPLINE_IDS,
    3: ALL_MOCK_DISCIPLINE_IDS,
    4: ALL_MOCK_DISCIPLINE_IDS,
    5: ALL_MOCK_DISCIPLINE_IDS,
    6: [MOCK_DISCIPLINES[0].id, MOCK_DISCIPLINES[1].id],
    7: [MOCK_DISCIPLINES[2].id, MOCK_DISCIPLINES[3].id],
};
/** Стор привязок проект–дисциплины (CreateDisciplineSettings / удаление). Влияет на GetDisciplinesExtendedByProject и GetMatrixData. */
const mockDisciplineSettingsByProject = new Map();
/** Добавить дисциплины к проекту (мок POST CreateDisciplineSettings). */
function addMockDisciplineSettings(projectId, disciplineIds) {
    const existing = mockDisciplineSettingsByProject.get(projectId) ?? [];
    const set = new Set([...existing, ...disciplineIds]);
    mockDisciplineSettingsByProject.set(projectId, Array.from(set));
}
/** Удалить привязки дисциплин к проекту (на уровне мок-стора; API удаления пока нет). */
function removeMockDisciplineSettings(projectId, disciplineIds) {
    const existing = mockDisciplineSettingsByProject.get(projectId) ?? [];
    const removeSet = new Set(disciplineIds);
    const next = existing.filter((id) => !removeSet.has(id));
    if (next.length === 0) {
        mockDisciplineSettingsByProject.delete(projectId);
    }
    else {
        mockDisciplineSettingsByProject.set(projectId, next);
    }
}
function getMockDisciplineSettingsAdded(projectId) {
    return mockDisciplineSettingsByProject.get(projectId) ?? [];
}
/**
 * Полный список дисциплин с name/email/engineers из единого источника + overrides.
 * Используется для GetDisciplinesExtendedList (без фильтра по проекту), чтобы email и имя совпадали со справочником 50008.
 */
function getMockDisciplinesExtendedList() {
    return MOCK_DISCIPLINE_RECORDS.map((base) => {
        const over = getDisciplineOverride(base.id);
        const ref = getMockDisciplinesWithOverrides().find((d) => d.id === base.id);
        return {
            ID: base.id,
            DisciplineName: ref?.name ?? over?.name ?? base.name,
            Engineer: over?.engineers ?? base.engineers ?? '',
            GroupID: over?.groupId ?? base.groupId ?? null,
            LeadID: over?.leadId ?? base.leadId ?? null,
            SharedMail: over?.email ?? base.email ?? '',
        };
    });
}
/**
 * Дисциплины по проекту для Discipline Dictionary Management.
 * Из матриц этого проекта + добавленные через мок CreateDisciplineSettings.
 */
function getMockDisciplinesExtendedByProject(projectId) {
    const rawList = getResultsArray(mockMatrixListResponse.results);
    const disciplineIdSet = new Set();
    for (const m of rawList) {
        if (m.ProjectID === projectId) {
            const ids = MOCK_DDM_DISCIPLINE_IDS[m.DDMID] ?? ALL_MOCK_DISCIPLINE_IDS;
            ids.forEach((id) => disciplineIdSet.add(id));
        }
    }
    getMockDisciplineSettingsAdded(projectId).forEach((id) => disciplineIdSet.add(id));
    const disciplinesWithOverrides = getMockDisciplinesWithOverrides();
    return Array.from(disciplineIdSet)
        .sort((a, b) => a - b)
        .map((id) => {
        const ref = disciplinesWithOverrides.find((d) => d.id === id);
        const over = getDisciplineOverride(id);
        const base = getMockDisciplineRecordById(id);
        return {
            ID: id,
            DisciplineName: ref?.name ?? over?.name ?? base?.name ?? `Discipline ${id}`,
            Engineer: over?.engineers ?? base?.engineers ?? '',
            GroupID: over?.groupId ?? base?.groupId ?? null,
            LeadID: over?.leadId ?? base?.leadId ?? null,
            SharedMail: over?.email ?? base?.email ?? (base != null ? '' : 'NULL'),
        };
    });
}
/** Поиск сырого элемента матрицы в мок-списке по ddmId или по scope */
function findMockMatrixRaw(ddmId, projectId, contractorId, contractId) {
    const rawList = getResultsArray(mockMatrixListResponse.results);
    let raw;
    if (ddmId != null && !Number.isNaN(ddmId)) {
        raw = rawList.find((m) => m.DDMID === ddmId);
    }
    if (!raw && projectId != null && contractorId != null && contractId != null) {
        raw = rawList.find((m) => m.ProjectID === projectId &&
            m.ContractorID === contractorId &&
            m.ContractID === contractId);
    }
    return raw ?? rawList[0];
}
/** Поиск матрицы в мок-списке по ddmId или по scope; возвращает Matrix с дисциплинами (базовые по матрице + добавленные через CreateDisciplineSettings по проекту). */
function findMockMatrix(ddmId, projectId, contractorId, contractId) {
    const raw = findMockMatrixRaw(ddmId, projectId, contractorId, contractId);
    const baseIds = MOCK_DDM_DISCIPLINE_IDS[raw.DDMID] ?? ALL_MOCK_DISCIPLINE_IDS;
    const addedIds = getMockDisciplineSettingsAdded(raw.ProjectID);
    const baseSet = new Set(baseIds);
    const addedOnly = addedIds.filter((id) => !baseSet.has(id));
    const disciplineIds = [...baseIds, ...addedOnly];
    const disciplinesWithOverrides = getMockDisciplinesWithOverrides();
    const disciplines = disciplineIds.map((id) => disciplinesWithOverrides.find((d) => d.id === id) ?? { id, name: getDisciplineOverride(id)?.name ?? `Discipline ${id}` });
    return {
        ddmId: raw.DDMID,
        project: {
            id: raw.ProjectID,
            name: getProjectNameOverride(raw.ProjectID) ?? raw.ProjectName,
        },
        contractor: {
            id: raw.ContractorID,
            name: getContractorNameOverride(raw.ContractorID) ?? raw.ContractorName,
        },
        contract: {
            id: raw.ContractID,
            number: getContractNumberOverride(raw.ContractID) ?? raw.ContractCode,
        },
        disciplines,
        status: raw.Status,
        hasRunningWf: raw.HasRunningWf === 1,
        createdAt: raw.Date,
    };
}
const MOCK_DOCUMENT_TITLES = [
    'Sample document',
    'Another document',
    'Design Basis Memorandum',
    'Process Flow Diagram',
    'Piping and Instrumentation Diagram',
    'Equipment List',
    'Line List',
    'Instrument List',
    'Electrical Single Line Diagram',
    'Civil Layout',
    'Structural Drawings',
    'Hazard Study Report',
    'Environmental Impact Assessment',
    'Control Narrative',
    'Cause and Effect Matrix',
    'Emergency Shutdown Philosophy',
    'Operating Manual',
    'Maintenance Procedure',
    'Inspection Test Plan',
    'Material Take-Off',
    'Vendor Data Requirement',
    'Interface Document',
    'As-Built Dossier',
    'Commissioning Procedure',
    'Handover Certificate',
    'Safety Case',
    'Risk Assessment',
    'Spare Parts List',
    'Training Material',
    'Project Execution Plan',
];
/** Мок-документы матрицы по заголовку (общая фабрика; много документов для объёмной матрицы) */
function buildMockMatrixDocuments(header) {
    if (header.ddmId === 7) {
        return [];
    }
    const disciplines = header.disciplines ?? [];
    const emptyRoles = disciplines.reduce((acc, d) => {
        acc[String(d.id)] = _entities_matrix_lib_constants__WEBPACK_IMPORTED_MODULE_0__.MATRIX_ROLE_CODES.EMPTY;
        return acc;
    }, {});
    return MOCK_DOCUMENT_TITLES.map((title, index) => {
        const docNum = String(index + 1).padStart(3, '0');
        const disciplineIndex = index % disciplines.length;
        const discipline = disciplines[disciplineIndex];
        const disciplineId = discipline?.id != null ? String(discipline.id) : '';
        const roles = { ...emptyRoles };
        if (disciplineId) {
            const roleChoice = index % 3;
            roles[disciplineId] =
                roleChoice === 0
                    ? _entities_matrix_lib_constants__WEBPACK_IMPORTED_MODULE_0__.MATRIX_ROLE_CODES.APPROVER
                    : roleChoice === 1
                        ? _entities_matrix_lib_constants__WEBPACK_IMPORTED_MODULE_0__.MATRIX_ROLE_CODES.REVIEWER
                        : _entities_matrix_lib_constants__WEBPACK_IMPORTED_MODULE_0__.MATRIX_ROLE_CODES.FOR_INFORMATION;
        }
        return {
            id: index + 1,
            documentNumber: `DOC-${docNum}`,
            documentTitle: title,
            disciplineName: discipline?.name ?? '',
            roles,
            documentStatus: index % 4 === 0 ? 'Pending Review' : 'Active',
        };
    });
}
/** Мок ответа getMatrix по ddmId или по scope (раздел 3.2 ФД): header + documents */
function getMockMatrixResponse(options) {
    const header = 'ddmId' in options
        ? findMockMatrix(options.ddmId)
        : findMockMatrix(undefined, options.projectId, options.contractorId, options.contractId);
    return { results: { header, documents: buildMockMatrixDocuments(header) } };
}
/** Мок ответа GET GetMatrixData в формате API: links + results (сырые данные матрицы и документов) */
function getMockGetMatrixDataApiResponse(options) {
    const raw = findMockMatrixRaw('ddmId' in options ? options.ddmId : undefined, 'projectId' in options ? options.projectId : undefined, 'contractorId' in options ? options.contractorId : undefined, 'contractId' in options ? options.contractId : undefined);
    const header = findMockMatrix('ddmId' in options ? options.ddmId : undefined, 'projectId' in options ? options.projectId : undefined, 'contractorId' in options ? options.contractorId : undefined, 'contractId' in options ? options.contractId : undefined);
    const documents = buildMockMatrixDocuments(header);
    const results = {
        AuthorID: raw.AuthorID,
        AuthorName: raw.AuthorName,
        ContractCode: raw.ContractCode,
        ContractID: raw.ContractID,
        ContractName: raw.ContractName,
        ContractorCode: raw.ContractorCode,
        ContractorID: raw.ContractorID,
        ContractorName: raw.ContractorName,
        Date: raw.Date,
        DDMID: raw.DDMID,
        HasRunningWf: raw.HasRunningWf ?? 0,
        ProjectCode: raw.ProjectCode,
        ProjectID: raw.ProjectID,
        ProjectName: raw.ProjectName,
        Status: raw.Status,
        StatusDescription: raw.StatusDescription,
        StatusID: raw.StatusID,
        UpdateDate: raw.UpdateDate,
        disciplines: header.disciplines?.map((d) => ({
            DisciplineID: d.id,
            DisciplineName: d.name ?? '',
        })) ?? [],
        documents: documents.map((doc) => (0,_entities_matrix_api_mappers__WEBPACK_IMPORTED_MODULE_1__.mapMatrixDocumentToDocumentRaw)(doc, raw.DDMID)),
    };
    return {
        links: {
            data: {
                self: {
                    body: '',
                    content_type: '',
                    href: '/api/v2/ddm/GetMatrixData',
                    method: 'GET',
                    name: '',
                },
            },
        },
        results,
    };
}
/** Мок ответа createMatrix: матрица по projectId, contractorId, contractId, disciplineIds (ФД Step 2.1) */
function getMockMatrixFromCreatePayload(projectId, contractorId, contractId, disciplineIds = []) {
    const pid = Number(projectId) || 1;
    const cid = Number(contractorId) || 1;
    const kid = Number(contractId) || 1;
    const project = MOCK_PROJECTS.find((p) => p.id === pid) ?? MOCK_PROJECTS[0];
    const contractor = MOCK_CONTRACTORS.find((c) => c.id === cid) ?? MOCK_CONTRACTORS[0];
    const contract = MOCK_CONTRACTS.find((c) => c.id === kid) ?? MOCK_CONTRACTS[0];
    const disciplinesWithOverrides = getMockDisciplinesWithOverrides();
    const disciplines = disciplineIds
        .map((id) => disciplinesWithOverrides.find((d) => d.id === id) ?? { id, name: getDisciplineOverride(id)?.name ?? `Discipline ${id}` })
        .filter((d) => d != null);
    const ddmId = Math.max(1, ...getResultsArray(mockMatrixListResponse.results).map((m) => m.DDMID)) + 1;
    return {
        ddmId,
        project: { id: project.id, name: getProjectNameOverride(pid) ?? project.name },
        contractor: { id: contractor.id, name: getContractorNameOverride(cid) ?? contractor.name },
        contract: { id: contract.id, number: getContractNumberOverride(kid) ?? contract.number },
        disciplines,
        status: 'Draft',
        hasRunningWf: false,
        createdAt: new Date().toISOString(),
    };
}


/***/ },

/***/ "./src/api-mocks/data/reports-mock-data.ts"
/*!*************************************************!*\
  !*** ./src/api-mocks/data/reports-mock-data.ts ***!
  \*************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   getMockDisciplineCompletionChartResponse: () => (/* binding */ getMockDisciplineCompletionChartResponse),
/* harmony export */   getMockDueSoonDDMsResponse: () => (/* binding */ getMockDueSoonDDMsResponse),
/* harmony export */   getMockReportsDashboardResponse: () => (/* binding */ getMockReportsDashboardResponse),
/* harmony export */   getMockWorkloadByDisciplineResponse: () => (/* binding */ getMockWorkloadByDisciplineResponse)
/* harmony export */ });
/* harmony import */ var _matrix_mock_data__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./matrix-mock-data */ "./src/api-mocks/data/matrix-mock-data.ts");
/**
 * Мок-данные для API отчётов (дашборд и экспорт).
 * Строится на основе моков матрицы (GetMatrixList).
 */


function getResultsArray(results) {
    return Array.isArray(results) ? results : results.data ?? [];
}
function addDays(iso, days) {
    const d = new Date(iso);
    d.setDate(d.getDate() + days);
    return d.toISOString().slice(0, 10);
}
function daysBetween(fromIso, toIso) {
    const a = new Date(fromIso.slice(0, 10));
    const b = new Date(toIso.slice(0, 10));
    return Math.round((b.getTime() - a.getTime()) / (24 * 60 * 60 * 1000));
}
const TODAY = new Date().toISOString().slice(0, 10);
/**
 * Формирует мок-ответ GetReportsDashboard из списка матриц.
 */
function getMockReportsDashboardResponse() {
    const listResponse = (0,_matrix_mock_data__WEBPACK_IMPORTED_MODULE_0__.getMockMatrixListResponseWithOverrides)();
    const rawList = getResultsArray(listResponse.results);
    const currentDdms = rawList
        .filter((m) => m.Status === 'In Progress' || m.Status === 'Awaiting Approval')
        .slice(0, 10)
        .map((m, index) => {
        const startDate = m.Date?.slice(0, 10) ?? TODAY;
        const plannedEnd = addDays(startDate, 5 + index * 2);
        const daysRemaining = daysBetween(TODAY, plannedEnd);
        const completion = Math.min(100, 20 + index * 15 + (m.Status === 'Awaiting Approval' ? 50 : 0));
        return {
            projectId: m.ProjectID,
            projectName: (0,_matrix_mock_data__WEBPACK_IMPORTED_MODULE_0__.getProjectNameOverride)(m.ProjectID) ?? m.ProjectName,
            contractorId: m.ContractorID,
            contractor: (0,_matrix_mock_data__WEBPACK_IMPORTED_MODULE_0__.getContractorNameOverride)(m.ContractorID) ?? m.ContractorName,
            contractId: m.ContractID,
            contractNumber: m.ContractCode ?? '',
            ddmId: m.DDMID,
            ddmStartDate: startDate,
            plannedCompletionDate: plannedEnd,
            daysRemainingOrOverdue: daysRemaining,
            currentStatus: m.Status,
            completionByDisciplinePercent: completion,
        };
    });
    const disciplineCompletion = _matrix_mock_data__WEBPACK_IMPORTED_MODULE_0__.MOCK_DISCIPLINE_RECORDS.slice(0, 12).map((d, i) => {
        const pct = (i * 8) % 100;
        return {
            disciplineId: d.id,
            disciplineName: d.name,
            percentCompleted: pct,
            isZero: pct === 0,
            isOverdue: i % 5 === 2,
        };
    });
    const ddmsDueSoon = rawList
        .filter((m) => m.Status === 'In Progress' || m.Status === 'Awaiting Approval')
        .slice(0, 5)
        .map((m, index) => {
        const startDate = m.Date?.slice(0, 10) ?? TODAY;
        const dueDate = addDays(startDate, index - 1);
        const daysLeft = daysBetween(TODAY, dueDate);
        const overdue = daysLeft < 0;
        return {
            ddmId: m.DDMID,
            projectId: m.ProjectID,
            contractorId: m.ContractorID,
            contractId: m.ContractID,
            projectName: (0,_matrix_mock_data__WEBPACK_IMPORTED_MODULE_0__.getProjectNameOverride)(m.ProjectID) ?? m.ProjectName,
            dueDate,
            daysLeft: overdue ? daysLeft : daysLeft,
            overdue,
            taskLink: `#ddm/${m.DDMID}`,
        };
    });
    const workloadByDiscipline = _matrix_mock_data__WEBPACK_IMPORTED_MODULE_0__.MOCK_DISCIPLINE_RECORDS.slice(0, 10).map((d, i) => ({
        disciplineId: d.id,
        disciplineName: d.name,
        unassigned: (i % 3) + 1,
        assignedNotCompleted: (i % 2) + 2,
        completed: (i % 4) + 3,
    }));
    return {
        currentDdms,
        disciplineCompletion,
        ddmsDueSoon,
        workloadByDiscipline,
    };
}
function getMockDueSoonDDMsResponse() {
    return {
        "links": {
            "data": {
                "self": {
                    "body": "",
                    "content_type": "",
                    "href": "/api/v2/ddm/reports/GetDDMsDueSoon",
                    "method": "GET",
                    "name": ""
                }
            }
        },
        "results": {
            "data": [
                {
                    "ddmid": 1003,
                    "projectname": "Project 1",
                    "duedate": "2026-03-20T00:00:00",
                    "daysremainingoverdue": -3,
                    "tasklink": "/otcs/cs.exe/app/processes/11650210/11650210/1"
                },
                {
                    "ddmid": 1002,
                    "projectname": "Project 2",
                    "duedate": "2026-03-25T00:00:00",
                    "daysremainingoverdue": 2,
                    "tasklink": "/otcs/cs.exe/app/processes/11650210/11650210/1"
                },
                {
                    "ddmid": 1002,
                    "projectname": "Project 2",
                    "duedate": "2026-03-25T00:00:00",
                    "daysremainingoverdue": 2,
                    "tasklink": "/otcs/cs.exe/app/processes/11650210/11650210/1"
                },
                {
                    "ddmid": 1002,
                    "projectname": "Project 2",
                    "duedate": "2026-03-25T00:00:00",
                    "daysremainingoverdue": 2,
                    "tasklink": "/otcs/cs.exe/app/processes/11650210/11650210/1"
                },
                {
                    "ddmid": 1002,
                    "projectname": "Project 2",
                    "duedate": "2026-03-25T00:00:00",
                    "daysremainingoverdue": 2,
                    "tasklink": "/otcs/cs.exe/app/processes/11650210/11650210/1"
                },
                {
                    "ddmid": 1002,
                    "projectname": "Project 2",
                    "duedate": "2026-03-25T00:00:00",
                    "daysremainingoverdue": 2,
                    "tasklink": "/otcs/cs.exe/app/processes/11650210/11650210/1"
                },
                {
                    "ddmid": 1002,
                    "projectname": "Project 2",
                    "duedate": "2026-03-25T00:00:00",
                    "daysremainingoverdue": 2,
                    "tasklink": "/otcs/cs.exe/app/processes/11650210/11650210/1"
                },
            ],
            "pageNumber": 1,
            "pageSize": 2,
            "totalCount": 100
        }
    };
}
function getMockDisciplineCompletionChartResponse() {
    return {
        links: {
            data: {
                self: {
                    body: '',
                    content_type: '',
                    href: '/api/v2/ddm/reports/GetDisciplineCompletionChart',
                    method: 'GET',
                    name: '',
                },
            },
        },
        results: {
            data: [
                {
                    disciplineid: 102,
                    disciplinename: 'PED_Civil',
                    completionpercent: 0,
                    iszerocompletion: 1,
                    hasoverdue: 0,
                },
                {
                    disciplineid: 101,
                    disciplinename: 'PED_Piping',
                    completionpercent: 66.67,
                    iszerocompletion: 0,
                    hasoverdue: 1,
                },
                {
                    disciplineid: 103,
                    disciplinename: 'Technical Safety',
                    completionpercent: 0,
                    iszerocompletion: 1,
                    hasoverdue: 0,
                },
            ],
            totalCount: 3,
        },
    };
}
function getMockWorkloadByDisciplineResponse() {
    return {
        "links": {
            "data": {
                "self": {
                    "body": "",
                    "content_type": "",
                    "href": "/api/v2/ddm/reports/GetCurrentWorkloadByDiscipline",
                    "method": "GET",
                    "name": ""
                }
            }
        },
        "results": {
            "data": [
                {
                    "disciplineid": 1011,
                    "disciplinename": "DCC1",
                    "unassignedtasks": 1,
                    "assignednotcompletedtasks": 2,
                    "completedtasks": 3,
                    "overduetasks": 0,
                    "totaltasks": 6
                },
                {
                    "disciplineid": 1017,
                    "disciplinename": "DCC10",
                    "unassignedtasks": 1,
                    "assignednotcompletedtasks": 2,
                    "completedtasks": 5,
                    "overduetasks": 0,
                    "totaltasks": 8
                },
                {
                    "disciplineid": 1018,
                    "disciplinename": "DCC11",
                    "unassignedtasks": 2,
                    "assignednotcompletedtasks": 3,
                    "completedtasks": 6,
                    "overduetasks": 0,
                    "totaltasks": 11
                },
                {
                    "disciplineid": 1019,
                    "disciplinename": "DCC111",
                    "unassignedtasks": 3,
                    "assignednotcompletedtasks": 2,
                    "completedtasks": 3,
                    "overduetasks": 0,
                    "totaltasks": 8
                },
                {
                    "disciplineid": 1012,
                    "disciplinename": "DCC2",
                    "unassignedtasks": 2,
                    "assignednotcompletedtasks": 3,
                    "completedtasks": 4,
                    "overduetasks": 0,
                    "totaltasks": 9
                },
                {
                    "disciplineid": 1013,
                    "disciplinename": "DCC3",
                    "unassignedtasks": 3,
                    "assignednotcompletedtasks": 2,
                    "completedtasks": 5,
                    "overduetasks": 0,
                    "totaltasks": 10
                },
                {
                    "disciplineid": 1014,
                    "disciplinename": "DCC4",
                    "unassignedtasks": 1,
                    "assignednotcompletedtasks": 3,
                    "completedtasks": 6,
                    "overduetasks": 0,
                    "totaltasks": 10
                },
                {
                    "disciplineid": 1015,
                    "disciplinename": "DCC5",
                    "unassignedtasks": 2,
                    "assignednotcompletedtasks": 2,
                    "completedtasks": 3,
                    "overduetasks": 0,
                    "totaltasks": 7
                },
                {
                    "disciplineid": 1016,
                    "disciplinename": "DCC9",
                    "unassignedtasks": 3,
                    "assignednotcompletedtasks": 3,
                    "completedtasks": 4,
                    "overduetasks": 0,
                    "totaltasks": 10
                },
                {
                    "disciplineid": 1020,
                    "disciplinename": "DCC999",
                    "unassignedtasks": 1,
                    "assignednotcompletedtasks": 3,
                    "completedtasks": 4,
                    "overduetasks": 0,
                    "totaltasks": 8
                },
                {
                    "disciplineid": 1202,
                    "disciplinename": "FILTER_AUTOMATION_C",
                    "unassignedtasks": 0,
                    "assignednotcompletedtasks": 2,
                    "completedtasks": 1,
                    "overduetasks": 0,
                    "totaltasks": 3
                },
                {
                    "disciplineid": 1102,
                    "disciplinename": "FILTER_CIVIL_B",
                    "unassignedtasks": 0,
                    "assignednotcompletedtasks": 1,
                    "completedtasks": 1,
                    "overduetasks": 1,
                    "totaltasks": 3
                },
                {
                    "disciplineid": 1201,
                    "disciplinename": "FILTER_ELECTRICAL_C",
                    "unassignedtasks": 2,
                    "assignednotcompletedtasks": 0,
                    "completedtasks": 1,
                    "overduetasks": 0,
                    "totaltasks": 3
                },
                {
                    "disciplineid": 1101,
                    "disciplinename": "FILTER_PIPING_B",
                    "unassignedtasks": 1,
                    "assignednotcompletedtasks": 1,
                    "completedtasks": 1,
                    "overduetasks": 0,
                    "totaltasks": 3
                },
                {
                    "disciplineid": 102,
                    "disciplinename": "PED_Civil",
                    "unassignedtasks": 0,
                    "assignednotcompletedtasks": 2,
                    "completedtasks": 0,
                    "overduetasks": 0,
                    "totaltasks": 2
                },
                {
                    "disciplineid": 101,
                    "disciplinename": "PED_Piping",
                    "unassignedtasks": 0,
                    "assignednotcompletedtasks": 0,
                    "completedtasks": 2,
                    "overduetasks": 1,
                    "totaltasks": 3
                }
            ],
            "totalCount": 16
        }
    };
}


/***/ },

/***/ "./src/api-mocks/data/user-mock-data.ts"
/*!**********************************************!*\
  !*** ./src/api-mocks/data/user-mock-data.ts ***!
  \**********************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   getMockUserById: () => (/* binding */ getMockUserById),
/* harmony export */   mockUser: () => (/* binding */ mockUser),
/* harmony export */   mockUsersList: () => (/* binding */ mockUsersList)
/* harmony export */ });
/**
 * Мок-данные для API пользователя (dev / mock-режим).
 */
const baseUser = (overrides) => {
    const { display_name, ...rest } = overrides;
    return {
        time_zone: 0,
        display_language: 'en',
        group_id: 1,
        type: 0,
        type_name: 'User',
        deleted: false,
        privilege_login: true,
        privilege_public_access: false,
        privilege_system_admin_rights: false,
        privilege_user_admin_rights: false,
        privilege_content_manager: false,
        privilege_grant_discovery: false,
        privilege_modify_users: false,
        privilege_modify_groups: false,
        first_name: overrides.first_name ?? display_name?.split(' ')[0] ?? '',
        last_name: overrides.last_name ?? display_name?.split(' ')[1] ?? '',
        initials: overrides.initials ?? '?',
        ...rest,
        display_name,
    };
};
/** Мок текущего пользователя (GET /auth) */
const mockUser = baseUser({
    id: 1,
    name: 'dev.user',
    display_name: 'Dev User',
    first_name: 'Dev',
    last_name: 'User',
    initials: 'DU',
});
/** Мок списка пользователей для выбора (ответственные инженеры и т.д.) */
const mockUsersList = [
    baseUser({ id: 10, name: 'sdyko.g', display_name: 'Sdyko G', first_name: 'Sdyko', last_name: 'G', initials: 'SG' }),
    baseUser({ id: 11, name: 'brown.g', display_name: 'Brown G', first_name: 'Brown', last_name: 'G', initials: 'BG' }),
    baseUser({ id: 12, name: 'banwo.a', display_name: 'Banwo A', first_name: 'Banwo', last_name: 'A', initials: 'BA' }),
    baseUser({ id: 13, name: 'minenko.d', display_name: 'Minenko D', first_name: 'Minenko', last_name: 'D', initials: 'MD' }),
    baseUser({ id: 14, name: 'alao.o', display_name: 'Alao O', first_name: 'Alao', last_name: 'O', initials: 'AO' }),
];
/** Для mock getUserById: вернуть пользователя из списка или заглушку по id. */
function getMockUserById(userId) {
    const found = mockUsersList.find((u) => u.id === userId);
    if (found)
        return found;
    return baseUser({
        id: userId,
        name: `user.${userId}`,
        display_name: `User ${userId}`,
        first_name: 'User',
        last_name: String(userId),
        initials: String(userId).slice(0, 2).toUpperCase() || '?',
    });
}


/***/ },

/***/ "./src/api-mocks/impl.ts"
/*!*******************************!*\
  !*** ./src/api-mocks/impl.ts ***!
  \*******************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   getMockResponse: () => (/* binding */ getMockResponse)
/* harmony export */ });
/* harmony import */ var _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! @shared/config/endpoints */ "./src/shared/config/endpoints.ts");
/* harmony import */ var _api_mocks_data_user_mock_data__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @api-mocks/data/user-mock-data */ "./src/api-mocks/data/user-mock-data.ts");
/* harmony import */ var _api_mocks_data_group_mock_data__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @api-mocks/data/group-mock-data */ "./src/api-mocks/data/group-mock-data.ts");
/* harmony import */ var _api_mocks_data_dictionaries_mocks_mock_data__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @api-mocks/data/dictionaries-mocks/mock-data */ "./src/api-mocks/data/dictionaries-mocks/mock-data.ts");
/* harmony import */ var _api_mocks_data_dictionaries_mocks_mock_dictionary_store__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @api-mocks/data/dictionaries-mocks/mock-dictionary-store */ "./src/api-mocks/data/dictionaries-mocks/mock-dictionary-store.ts");
/* harmony import */ var _api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @api-mocks/data/matrix-mock-data */ "./src/api-mocks/data/matrix-mock-data.ts");
/* harmony import */ var _api_mocks_data_reports_mock_data__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! @api-mocks/data/reports-mock-data */ "./src/api-mocks/data/reports-mock-data.ts");
/* harmony import */ var _api_mocks_data_audit_mock_data__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! @api-mocks/data/audit-mock-data */ "./src/api-mocks/data/audit-mock-data.ts");
/* harmony import */ var _api_mocks_data_engineer_replace_mock_data__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! @api-mocks/data/engineer-replace-mock-data */ "./src/api-mocks/data/engineer-replace-mock-data.ts");
/**
 * Реализация mock-ответов API (чанк api-mocks). Данные — только @api-mocks/data.
 */










const MOCK_DELAY_MS = 800;
let mockCreateDocumentIdCounter = 900000;
function delay(ms) {
    return new Promise((resolve) => setTimeout(resolve, ms));
}
async function getMockResponse(endpointId, _url, _data) {
    await delay(MOCK_DELAY_MS);
    switch (endpointId) {
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.MEMBEROF_LIST:
            return {
                results: [
                    {
                        data: {
                            properties: {
                                id: 1003,
                                type: 1,
                                name: 'PED : EDPM Reviewers',
                                name_formatted: 'PED : EDPM Reviewers',
                                description: 'PED : EDPM Reviewers',
                                deleted: false,
                                initials: '',
                                leader_id: null,
                                type_name: 'Group',
                            },
                        },
                    },
                ],
            };
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.AUDIT_LIST: {
            const idRaw = _data?.ID ?? _data?.id ?? _data?.ddmId;
            console.log("ddmId idRaw", idRaw);
            return (0,_api_mocks_data_audit_mock_data__WEBPACK_IMPORTED_MODULE_7__.getMockAuditResponse)();
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.USER_CURRENT:
            return _api_mocks_data_user_mock_data__WEBPACK_IMPORTED_MODULE_1__.mockUser;
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.USER_BY_ID: {
            let idRaw = _data?.ID ?? _data?.id;
            if (idRaw == null && _url) {
                const match = _url.match(/\/members\/(\d+)(?:\?|$)/);
                if (match)
                    idRaw = match[1];
            }
            const id = idRaw != null ? Number(idRaw) : 0;
            return (0,_api_mocks_data_user_mock_data__WEBPACK_IMPORTED_MODULE_1__.getMockUserById)(Number.isNaN(id) ? 0 : id);
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.USER_LIST:
            return _api_mocks_data_user_mock_data__WEBPACK_IMPORTED_MODULE_1__.mockUsersList;
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.USER_GROUP_MEMBERS: {
            const match = _url.match(/\/members\/(\d+)\/members(?:\?|$)/);
            const gid = match ? Number(match[1]) : 0;
            const filtered = _api_mocks_data_user_mock_data__WEBPACK_IMPORTED_MODULE_1__.mockUsersList.filter((u) => u.group_id === gid);
            return (filtered.length > 0 ? filtered : _api_mocks_data_user_mock_data__WEBPACK_IMPORTED_MODULE_1__.mockUsersList.slice(0, 3));
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.GROUP_LIST:
            return _api_mocks_data_group_mock_data__WEBPACK_IMPORTED_MODULE_2__.mockGroupsList;
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.GROUP_BY_ID: {
            const idRaw = _data?.ID ?? _data?.id;
            const id = idRaw != null ? Number(idRaw) : 0;
            return (0,_api_mocks_data_group_mock_data__WEBPACK_IMPORTED_MODULE_2__.getMockGroupById)(Number.isNaN(id) ? 0 : id);
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DICTIONARIES_LIST:
            return _api_mocks_data_dictionaries_mocks_mock_data__WEBPACK_IMPORTED_MODULE_3__.mockDictionariesList;
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DICTIONARIES_ACCESS_RIGHTS:
            return _api_mocks_data_dictionaries_mocks_mock_data__WEBPACK_IMPORTED_MODULE_3__.mockAccessRights;
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DICTIONARIES_DATA: {
            const dataMatch = _url.match(/GetDictionaryDataForUI\/(\d+)/);
            const dataDictId = dataMatch ? parseInt(dataMatch[1], 10) : 50010;
            return (0,_api_mocks_data_dictionaries_mocks_mock_data__WEBPACK_IMPORTED_MODULE_3__.getMockDictionaryDataByDictId)(dataDictId);
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DICTIONARIES_COLUMNS: {
            const colsMatch = _url.match(/getDictionaryColumns\/(\d+)/);
            const colsDictId = colsMatch ? parseInt(colsMatch[1], 10) : 50010;
            return (0,_api_mocks_data_dictionaries_mocks_mock_data__WEBPACK_IMPORTED_MODULE_3__.getMockDictionaryColumnsByDictId)(colsDictId);
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DICTIONARIES_FORM_SCHEMA: {
            const formDictId = _data?.dictID != null ? Number(_data.dictID) : 50010;
            return (0,_api_mocks_data_dictionaries_mocks_mock_data__WEBPACK_IMPORTED_MODULE_3__.getMockFormSchemaByDictId)(formDictId);
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DICTIONARIES_SAVE: {
            const pk = _data?.pk ?? 'Attr_RecordID';
            const dataStr = _data?.data;
            const pkValue = _data?.pkValue != null ? Number(_data.pkValue) : undefined;
            if (typeof dataStr === 'string') {
                try {
                    const items = JSON.parse(dataStr);
                    for (const item of items) {
                        const dictId = Number(item.DictID);
                        if (Number.isNaN(dictId))
                            continue;
                        const attrs = {};
                        let recordId = pkValue;
                        for (const a of item.AttrsData ?? []) {
                            const key = a.InternalAttrName;
                            if (!key)
                                continue;
                            const v = a.attrValue;
                            attrs[key] = v === undefined || v === null ? '' : (typeof v === 'number' ? v : String(v));
                            if (key === pk && (recordId == null || Number.isNaN(recordId))) {
                                recordId = typeof v === 'number' ? v : Number(v);
                            }
                        }
                        if (recordId != null && !Number.isNaN(recordId)) {
                            (0,_api_mocks_data_dictionaries_mocks_mock_dictionary_store__WEBPACK_IMPORTED_MODULE_4__.applyDictionarySave)(dictId, recordId, attrs);
                            if (dictId === 50008) {
                                // Двусторонняя связь на уровне моков: правка в справочнике 50008 → override → список DDM при refetch показывает те же данные.
                                const leadId = attrs.Attr_LeadID != null && String(attrs.Attr_LeadID).trim() !== ''
                                    ? Number(attrs.Attr_LeadID)
                                    : null;
                                const groupId = attrs.Attr_GroupID != null && String(attrs.Attr_GroupID).trim() !== ''
                                    ? Number(attrs.Attr_GroupID)
                                    : null;
                                (0,_api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__.setDisciplineOverride)(recordId, {
                                    name: attrs.Attr_Discipline != null ? String(attrs.Attr_Discipline) : undefined,
                                    email: attrs.Attr_SharedMail != null ? String(attrs.Attr_SharedMail) : undefined,
                                    engineers: attrs.Attr_Engineers != null ? String(attrs.Attr_Engineers) : undefined,
                                    leadId: leadId != null && Number.isNaN(leadId) ? null : leadId,
                                    groupId: groupId != null && Number.isNaN(groupId) ? null : groupId,
                                });
                            }
                            if (dictId === 50010) {
                                const name = attrs.Attr_Description != null ? String(attrs.Attr_Description) : '';
                                (0,_api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__.setProjectNameOverride)(recordId, name);
                            }
                            if (dictId === 50011) {
                                const name = attrs.Attr_Description != null ? String(attrs.Attr_Description) : '';
                                (0,_api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__.setContractorNameOverride)(recordId, name);
                            }
                            if (dictId === 50004) {
                                const number = attrs.Attr_Code != null ? String(attrs.Attr_Code) : '';
                                (0,_api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__.setContractNumberOverride)(recordId, number);
                            }
                        }
                    }
                }
                catch {
                    /* ignore parse errors */
                }
            }
            return _api_mocks_data_dictionaries_mocks_mock_data__WEBPACK_IMPORTED_MODULE_3__.mockSaveResponse;
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DICTIONARIES_DELETE: {
            const dictTableName = _data?.dictTableName;
            const recordId = _data?.recordId != null ? Number(_data.recordId) : NaN;
            const tableToDictId = {
                KPO_EDPM_DisciplineEngineers: 50008,
                KPO_EDPM_ProjectNames: 50010,
                KPO_EDPM_SupplierNames: 50011,
                KPO_EDPM_PurchaseOrders: 50004,
                KPO_DDM_DocumentStatuses: 53002,
                KPO_DDM_Roles: 53003,
            };
            const dictId = dictTableName ? tableToDictId[dictTableName] : undefined;
            if (dictId != null && !Number.isNaN(recordId)) {
                (0,_api_mocks_data_dictionaries_mocks_mock_dictionary_store__WEBPACK_IMPORTED_MODULE_4__.applyDictionaryDelete)(dictId, recordId);
            }
            return _api_mocks_data_dictionaries_mocks_mock_data__WEBPACK_IMPORTED_MODULE_3__.mockDeleteResponse;
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.MATRIX_LIST: {
            const full = (0,_api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__.getMockMatrixListResponseWithOverrides)();
            const rawList = Array.isArray(full.results)
                ? full.results
                : full.results?.data ?? [];
            const projectId = _data?.projectId;
            const contractorId = _data?.contractorId;
            const contractId = _data?.contractId;
            const status = _data?.status;
            const dateFrom = _data?.dateFrom;
            const dateTo = _data?.dateTo;
            const filtered = rawList.filter((m) => {
                if (projectId != null && projectId !== '' && String(m.ProjectID) !== projectId)
                    return false;
                if (contractorId != null && contractorId !== '' && String(m.ContractorID) !== contractorId)
                    return false;
                if (contractId != null && contractId !== '' && String(m.ContractID) !== contractId)
                    return false;
                if (status != null && status !== '' && m.Status !== status)
                    return false;
                if (dateFrom != null && dateFrom !== '') {
                    const createdDate = (m.Date ?? '').slice(0, 10);
                    if (createdDate < dateFrom)
                        return false;
                }
                if (dateTo != null && dateTo !== '') {
                    const createdDate = (m.Date ?? '').slice(0, 10);
                    if (createdDate > dateTo)
                        return false;
                }
                return true;
            });
            return { links: full.links, results: filtered };
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.MATRIX_CREATE: {
            let projectId = '1';
            let contractorId = '1';
            let contractId = '1';
            let disciplineIds = [];
            if (typeof _data?.data === 'string') {
                try {
                    const parsed = JSON.parse(_data.data);
                    projectId = String(parsed.ProjectID ?? 1);
                    contractorId = String(parsed.ContractorID ?? 1);
                    contractId = String(parsed.ContractID ?? 1);
                }
                catch {
                    /* empty */
                }
            }
            else {
                projectId = String(_data?.projectId ?? '1');
                contractorId = String(_data?.contractorId ?? '1');
                contractId = String(_data?.contractId ?? '1');
                const rawIds = _data?.disciplineIds;
                disciplineIds = Array.isArray(rawIds)
                    ? rawIds.map((n) => Number(n)).filter((n) => !Number.isNaN(n))
                    : [];
            }
            const matrix = (0,_api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__.getMockMatrixFromCreatePayload)(projectId, contractorId, contractId, disciplineIds);
            return { results: { matrix, id: matrix.ddmId, ID: matrix.ddmId } };
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.MATRIX_GET: {
            let idRaw = _data?.ID ?? _data?.id ?? _data?.ddmId;
            let projectIdRaw = _data?.projectId;
            let contractorIdRaw = _data?.contractorId;
            let contractIdRaw = _data?.contractId;
            if (typeof _data?.data === 'string') {
                try {
                    const parsed = JSON.parse(_data.data);
                    idRaw = parsed.ID ?? parsed.id;
                    projectIdRaw = parsed.ProjectID;
                    contractorIdRaw = parsed.ContractorID;
                    contractIdRaw = parsed.ContractID;
                }
                catch {
                    /* ignore */
                }
            }
            if (idRaw != null && idRaw !== '') {
                const ddmId = Number(idRaw);
                return (0,_api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__.getMockGetMatrixDataApiResponse)({ ddmId: Number.isNaN(ddmId) ? 1 : ddmId });
            }
            if (projectIdRaw != null &&
                contractorIdRaw != null &&
                contractIdRaw != null &&
                projectIdRaw !== '' &&
                contractorIdRaw !== '' &&
                contractIdRaw !== '') {
                const projectId = Number(projectIdRaw);
                const contractorId = Number(contractorIdRaw);
                const contractId = Number(contractIdRaw);
                if (!Number.isNaN(projectId) && !Number.isNaN(contractorId) && !Number.isNaN(contractId)) {
                    return (0,_api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__.getMockGetMatrixDataApiResponse)({ projectId, contractorId, contractId });
                }
            }
            return (0,_api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__.getMockGetMatrixDataApiResponse)({ ddmId: 1 });
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.MATRIX_IMPORT_FROM_EXCEL:
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.MATRIX_DOCUMENTS_FROM_EXCEL_FILE:
            return {
                links: { data: { self: { href: '/api/v2/ddm/ddm-import', method: 'POST', body: '', content_type: '', name: '' } } },
                results: {
                    columns: [
                        'Document Drawing Number / Ref.',
                        'Discipline',
                        'Document/Drawing Title',
                        'Book index',
                        'Book number',
                        'Document Status',
                        'Discipline One',
                        'Discipline Two',
                        'Discipline Three',
                        'Discipline Four',
                    ],
                    data: [
                        ['DRW-001', 'Civil', 'Site Plan', '1', null, 'Draft', '', '', '', ''],
                        ['DRW-002', 'Structural', 'Foundation Layout', '2', 'DRW-001', 'Pending Review', 'A', '', '', ''],
                        ['DRW-003', 'MEP', 'HVAC Schematic', null, null, 'Approved', '', 'R', 'I', ''],
                    ],
                    dataDDM: {
                        projectName: 'Mock Project',
                        contractorName: 'Mock Contractor',
                        contractNumber: 'MOCK-CONTRACT-001',
                    },
                },
            };
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.MATRIX_DELETE:
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.MATRIX_DELETE_DOCUMENT:
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.MATRIX_DELETE_DOCUMENTS:
            return undefined;
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.MATRIX_UPDATE_DOCUMENT:
            return undefined;
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.MATRIX_CREATE_DOCUMENT: {
            mockCreateDocumentIdCounter += 1;
            const nextId = mockCreateDocumentIdCounter;
            return {
                links: { data: { self: { body: '', content_type: '', href: '/api/v2/ddm/CreateDocument', method: 'POST', name: '' } } },
                results: { ok: true, value: nextId, warning: false },
            };
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.MATRIX_RUN_WF:
            {
                const ddmIdRaw = _data?.DDMID ?? _data?.ddmId ?? _data?.id;
                const ddmId = ddmIdRaw != null ? Number(ddmIdRaw) : NaN;
                if (!Number.isNaN(ddmId)) {
                    (0,_api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__.setMockMatrixStatus)(ddmId, 'In Progress');
                }
            }
            return {
                links: {
                    data: {
                        self: {
                            body: '',
                            content_type: '',
                            href: '/api/v2/ddm/RunWF',
                            method: 'POST',
                            name: '',
                        },
                    },
                },
                results: {},
            };
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DDM_EXPORT:
            return { results: { data: 'dGVzdA==' } };
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DDM_GET_DISCIPLINES_EXTENDED_LIST: {
            const listIdParam = _url &&
                (() => {
                    const m = _url.match(/[?&]ID=(\d+)/);
                    return m ? m[1] : undefined;
                })();
            const listProjectId = listIdParam != null ? Number(listIdParam) : null;
            const listResults = listProjectId != null && !Number.isNaN(listProjectId)
                ? (0,_api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__.getMockDisciplinesExtendedByProject)(listProjectId).map((d) => ({
                    ...d,
                    Projects: [String(listProjectId)],
                    users: [],
                }))
                : (0,_api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__.getMockDisciplinesExtendedList)().map((d) => ({
                    ...d,
                    Projects: null,
                    users: [],
                }));
            return {
                links: {
                    data: {
                        self: {
                            body: '',
                            content_type: '',
                            href: '/api/v2/ddm/GetDisciplinesExtendedList',
                            method: 'GET',
                            name: '',
                        },
                    },
                },
                results: listResults,
            };
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DDM_GET_DISCIPLINES_EXTENDED_BY_PROJECT: {
            const idParam = _data?.ID ??
                (_url &&
                    (() => {
                        const m = _url.match(/[?&]ID=(\d+)/);
                        return m ? m[1] : undefined;
                    })());
            const projectId = idParam != null ? Number(idParam) : null;
            const results = projectId != null && !Number.isNaN(projectId)
                ? (0,_api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__.getMockDisciplinesExtendedByProject)(projectId)
                : [];
            return {
                links: { data: { self: { body: '', content_type: '', href: '/api/v2/ddm/GetDisciplinesExtendedByProject', method: 'GET', name: '' } } },
                results,
            };
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DDM_GET_DISCIPLINE_EXTENDED_DATA: {
            const idRaw = _data?.ID ?? _data?.id ?? _data?.disciplineId;
            const id = idRaw != null ? Number(idRaw) : 0;
            const names = { 1: 'Civil', 2: 'Structural', 3: 'MEP' };
            const codes = { 1: 'CIV', 2: 'STR', 3: 'MEP' };
            return {
                results: {
                    id,
                    name: names[id] ?? `Discipline ${id}`,
                    code: codes[id] ?? '',
                    leadId: null,
                    responsibleUserIds: [],
                    groupId: null,
                    email: null,
                },
            };
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DDM_CREATE_DISCIPLINE_SETTINGS: {
            const projectIdRaw = _data?.ProjectID ?? _data?.projectId;
            const projectId = projectIdRaw != null ? Number(projectIdRaw) : NaN;
            const rawIdsStr = _data?.DisciplinesIDs ?? _data?.disciplineIds;
            let disciplineIds = [];
            if (typeof rawIdsStr === 'string') {
                const s = rawIdsStr.trim();
                if (s.startsWith('[')) {
                    try {
                        const arr = JSON.parse(s);
                        disciplineIds = arr.map((id) => Number(id)).filter((id) => !Number.isNaN(id));
                    }
                    catch {
                        /* ignore */
                    }
                }
                else {
                    const one = Number(s);
                    if (!Number.isNaN(one))
                        disciplineIds = [one];
                }
            }
            if (!Number.isNaN(projectId) && disciplineIds.length > 0) {
                (0,_api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__.addMockDisciplineSettings)(projectId, disciplineIds);
            }
            return { results: true };
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DDM_DELETE_DISCIPLINE_PROJECT: {
            const projectId = _data?.ProjectID != null ? Number(_data.ProjectID) : _data?.projectId != null ? Number(_data.projectId) : undefined;
            const disciplineId = _data?.DisciplineID != null ? Number(_data.DisciplineID) : _data?.disciplineId != null ? Number(_data.disciplineId) : undefined;
            if (projectId != null && !Number.isNaN(projectId) && disciplineId != null && !Number.isNaN(disciplineId)) {
                (0,_api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__.removeMockDisciplineSettings)(projectId, [disciplineId]);
            }
            return undefined;
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DDM_UPDATE_DISCIPLINE_EXTENDED: {
            const idRaw = _data?.ID ?? _data?.id;
            const dataStr = _data?.data;
            const disciplineId = idRaw != null ? Number(idRaw) : NaN;
            if (!Number.isNaN(disciplineId)) {
                let data = {};
                if (typeof dataStr === 'string') {
                    try {
                        data = JSON.parse(dataStr);
                    }
                    catch {
                        /* ignore */
                    }
                }
                else if (dataStr && typeof dataStr === 'object' && !Array.isArray(dataStr)) {
                    data = dataStr;
                }
                const hasEmail = 'MailAddress' in data;
                const hasLead = 'LeadID' in data;
                const hasGroup = 'GroupID' in data;
                if (hasEmail || hasLead || hasGroup) {
                    const email = hasEmail ? (data.MailAddress != null ? String(data.MailAddress) : '') : undefined;
                    const leadId = hasLead ? (data.LeadID != null ? Number(data.LeadID) : null) : undefined;
                    const groupId = hasGroup ? (data.GroupID != null ? Number(data.GroupID) : null) : undefined;
                    (0,_api_mocks_data_matrix_mock_data__WEBPACK_IMPORTED_MODULE_5__.setDisciplineOverride)(disciplineId, {
                        ...(email !== undefined ? { email } : {}),
                        ...(leadId !== undefined ? { leadId: leadId != null && Number.isNaN(leadId) ? null : leadId } : {}),
                        ...(groupId !== undefined ? { groupId: groupId != null && Number.isNaN(groupId) ? null : groupId } : {}),
                    });
                    // Двусторонняя связь на уровне моков: правка полей в настройках дисциплин (DDM) → патч справочника 50008.
                    (0,_api_mocks_data_dictionaries_mocks_mock_dictionary_store__WEBPACK_IMPORTED_MODULE_4__.applyDictionarySave)(50008, disciplineId, {
                        ...(email !== undefined ? { Attr_SharedMail: email } : {}),
                        ...(leadId !== undefined ? { Attr_LeadID: leadId ?? '' } : {}),
                        ...(groupId !== undefined ? { Attr_GroupID: groupId ?? '' } : {}),
                    });
                }
            }
            return undefined;
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DDM_GET_ENGINEER_PROJECTS_FOR_REPLACE: {
            const userIdRaw = _data?.userID ??
                (_url &&
                    (() => {
                        const m = _url.match(/[?&]userID=(\d+)/);
                        return m ? m[1] : undefined;
                    })());
            const userId = userIdRaw != null ? Number(userIdRaw) : NaN;
            return {
                links: {
                    data: {
                        self: {
                            body: '',
                            content_type: '',
                            href: '/api/v2/ddm/GetEngineerProjectsForReplace',
                            method: 'GET',
                            name: '',
                        },
                    },
                },
                results: !Number.isNaN(userId) ? (0,_api_mocks_data_engineer_replace_mock_data__WEBPACK_IMPORTED_MODULE_8__.getMockEngineerProjectsForReplace)(userId) : [],
            };
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DDM_GET_ENGINEER_EDITABLE_DISCIPLINES_BY_PROJECT: {
            const userIdRaw = _data?.UserID ??
                (_url &&
                    (() => {
                        const m = _url.match(/[?&]UserID=(\d+)/);
                        return m ? m[1] : undefined;
                    })());
            const projectIdRaw = _data?.ProjectID ??
                (_url &&
                    (() => {
                        const m = _url.match(/[?&]ProjectID=(\d+)/);
                        return m ? m[1] : undefined;
                    })());
            const userId = userIdRaw != null ? Number(userIdRaw) : NaN;
            const projectId = projectIdRaw != null ? Number(projectIdRaw) : NaN;
            const assignments = !Number.isNaN(userId) ? (0,_api_mocks_data_engineer_replace_mock_data__WEBPACK_IMPORTED_MODULE_8__.getMockEngineerProjectsForReplace)(userId) : [];
            // Явный пример scoped-edit для RBAC (engineers):
            // userID=1 (mock current user) имеет доступ к существующим disciplineId в существующих projectId.
            const scopedEditableExample = [
                { UserID: 1, ProjectID: 1, DisciplineID: 153 },
                { UserID: 1, ProjectID: 1, DisciplineID: 82 },
                { UserID: 1, ProjectID: 2, DisciplineID: 135 },
            ];
            const scopedByUser = scopedEditableExample.filter((item) => item.UserID === userId);
            const fromReplaceAssignments = assignments.map((item) => ({
                ProjectID: item.ProjectID,
                DisciplineID: item.DisciplineID,
            }));
            const merged = [...scopedByUser, ...fromReplaceAssignments];
            const unique = Array.from(new Map(merged.map((item) => [`${item.ProjectID}-${item.DisciplineID}`, item])).values());
            return {
                results: unique
                    .filter((item) => Number.isNaN(projectId) || item.ProjectID === projectId)
                    .map((item) => ({ DisciplineID: item.DisciplineID })),
            };
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DDM_REPLACE_ENGINEER_IN_PROJECTS: {
            const raw = _data?.items;
            let items = [];
            if (typeof raw === 'string') {
                try {
                    const parsed = JSON.parse(raw);
                    if (Array.isArray(parsed))
                        items = parsed;
                }
                catch {
                    /* ignore parse errors */
                }
            }
            const results = (0,_api_mocks_data_engineer_replace_mock_data__WEBPACK_IMPORTED_MODULE_8__.replaceMockEngineerInProjects)(items);
            return {
                links: {
                    data: {
                        self: {
                            body: '',
                            content_type: '',
                            href: '/api/v2/ddm/ReplaceEngineerInProjects',
                            method: 'PUT',
                            name: '',
                        },
                    },
                },
                results,
            };
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.REPORTS_DASHBOARD:
            return (0,_api_mocks_data_reports_mock_data__WEBPACK_IMPORTED_MODULE_6__.getMockReportsDashboardResponse)();
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.REPORTS_CURRENT_DDMS: {
            const outputRaw = _data?.output;
            if (typeof outputRaw === 'string' && outputRaw.includes('excelBase64')) {
                return {
                    links: {
                        data: {
                            self: { body: '', content_type: '', href: '/api/v2/ddm/reports/GetCurrentDDMs', method: 'GET', name: '' },
                        },
                    },
                    results: {
                        contentType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
                        data: 'dGVzdA==',
                        fileName: 'GetCurrentDDMs.xlsx',
                    },
                };
            }
            const dashboard = (0,_api_mocks_data_reports_mock_data__WEBPACK_IMPORTED_MODULE_6__.getMockReportsDashboardResponse)();
            const allRows = dashboard.currentDdms ?? [];
            const paginationRaw = _data?.pagination;
            let pageNumber = 1;
            let pageSize = 10;
            if (typeof paginationRaw === 'string' && paginationRaw.trim()) {
                try {
                    const parsed = JSON.parse(paginationRaw);
                    if (parsed.pageNumber != null)
                        pageNumber = Number(parsed.pageNumber) || 1;
                    if (parsed.pageSize != null)
                        pageSize = Number(parsed.pageSize) || 10;
                }
                catch {
                    /* ignore */
                }
            }
            let projectId;
            let contractorId;
            let contractId;
            const filtersRaw = _data?.filters;
            if (typeof filtersRaw === 'string' && filtersRaw.trim() && filtersRaw.trim() !== '{}') {
                try {
                    const f = JSON.parse(filtersRaw);
                    if (f.ProjectID != null && !Number.isNaN(Number(f.ProjectID)))
                        projectId = Number(f.ProjectID);
                    if (f.ContractorID != null && !Number.isNaN(Number(f.ContractorID)))
                        contractorId = Number(f.ContractorID);
                    if (f.ContractID != null && !Number.isNaN(Number(f.ContractID)))
                        contractId = Number(f.ContractID);
                }
                catch {
                    /* ignore */
                }
            }
            const filtered = allRows.filter((r) => {
                if (projectId != null && !Number.isNaN(projectId) && r.projectId !== projectId)
                    return false;
                if (contractorId != null && !Number.isNaN(contractorId) && r.contractorId !== contractorId)
                    return false;
                if (contractId != null && !Number.isNaN(contractId) && r.contractId !== contractId)
                    return false;
                return true;
            });
            const totalCount = filtered.length;
            const start = Math.max(0, (pageNumber - 1) * pageSize);
            const pageRows = filtered.slice(start, start + pageSize);
            return {
                links: {
                    data: {
                        self: {
                            body: '',
                            content_type: '',
                            href: '/api/v2/ddm/GetCurrentDDMs',
                            method: 'GET',
                            name: '',
                        },
                    },
                },
                results: {
                    data: pageRows.map((r) => ({
                        projectname: r.projectName,
                        contractor: r.contractor,
                        ddmstartdate: r.ddmStartDate,
                        plannedcompletiondate: r.plannedCompletionDate,
                        daysremainingoroverdue: r.daysRemainingOrOverdue,
                        currentstatus: r.currentStatus,
                        completionbydisciplinepercent: r.completionByDisciplinePercent,
                        // ids (если бек их не вернет — фронт всё равно покажет таблицу)
                        ddmid: r.ddmId,
                        projectid: r.projectId,
                        contractorid: r.contractorId,
                        contractid: r.contractId,
                        contractnumber: r.contractNumber,
                    })),
                    totalCount,
                },
            };
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.REPORTS_EXPORT:
            return { ok: true, message: 'Report export requested' };
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DUE_SOON_DDMS: {
            const outputRaw = _data?.output;
            if (typeof outputRaw === 'string' && outputRaw.includes('excelBase64')) {
                return {
                    links: {
                        data: {
                            self: { body: '', content_type: '', href: '/api/v2/ddm/reports/GetDDMsDueSoon', method: 'GET', name: '' },
                        },
                    },
                    results: {
                        contentType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
                        data: 'dGVzdA==',
                        fileName: 'DDMsDueSoon_report.xlsx',
                    },
                };
            }
            const dueSoonDDMs = (0,_api_mocks_data_reports_mock_data__WEBPACK_IMPORTED_MODULE_6__.getMockDueSoonDDMsResponse)();
            return dueSoonDDMs;
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.WORKLOAD_BY_DISCIPLINE: {
            const outputRawW = _data?.output;
            if (typeof outputRawW === 'string' && outputRawW.includes('excelBase64')) {
                return {
                    links: {
                        data: {
                            self: {
                                body: '',
                                content_type: '',
                                href: '/api/v2/ddm/reports/GetCurrentWorkloadByDiscipline',
                                method: 'GET',
                                name: '',
                            },
                        },
                    },
                    results: {
                        contentType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
                        data: 'dGVzdA==',
                        fileName: 'WorkloadByDiscipline_report.xlsx',
                    },
                };
            }
            return (0,_api_mocks_data_reports_mock_data__WEBPACK_IMPORTED_MODULE_6__.getMockWorkloadByDisciplineResponse)();
        }
        case _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DISCIPLINE_COMPLETION_CHART: {
            const outputRawDc = _data?.output;
            if (typeof outputRawDc === 'string' && outputRawDc.includes('excelBase64')) {
                return {
                    links: {
                        data: {
                            self: {
                                body: '',
                                content_type: '',
                                href: '/api/v2/ddm/reports/GetDisciplineCompletionChart',
                                method: 'GET',
                                name: '',
                            },
                        },
                    },
                    results: {
                        contentType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
                        data: 'dGVzdA==',
                        fileName: 'DisciplineCompletion_report.xlsx',
                    },
                };
            }
            const response = (0,_api_mocks_data_reports_mock_data__WEBPACK_IMPORTED_MODULE_6__.getMockDisciplineCompletionChartResponse)();
            const allRows = response.results.data;
            const paginationRaw = _data?.pagination;
            let pageNumber = 1;
            let pageSize = 8;
            if (typeof paginationRaw === 'string' && paginationRaw.trim()) {
                try {
                    const parsed = JSON.parse(paginationRaw);
                    if (parsed.pageNumber != null)
                        pageNumber = Number(parsed.pageNumber) || 1;
                    if (parsed.pageSize != null)
                        pageSize = Number(parsed.pageSize) || 8;
                }
                catch {
                    /* ignore */
                }
            }
            const start = Math.max(0, (pageNumber - 1) * pageSize);
            const pageRows = allRows.slice(start, start + pageSize);
            return {
                ...response,
                results: {
                    data: pageRows,
                    totalCount: allRows.length,
                    pageNumber,
                    pageSize,
                },
            };
        }
        default:
            return {};
    }
}


/***/ },

/***/ "./src/entities/matrix/api/mappers.ts"
/*!********************************************!*\
  !*** ./src/entities/matrix/api/mappers.ts ***!
  \********************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   mapMatrixDocumentToDocumentRaw: () => (/* binding */ mapMatrixDocumentToDocumentRaw)
/* harmony export */ });
/**
 * Маппинг доменной модели матрицы ↔ сырой формат API.
 * Обратное преобразование (raw → domain) — в matrix-api.ts (mapGetMatrixDataResponseToMatrixResponse).
 */
/**
 * Преобразует документ матрицы (домен) в сырой документ API GetMatrixData.
 * Роль в API — строка из справочника, может быть пустой и расширяемой.
 */
function mapMatrixDocumentToDocumentRaw(document, ddmId) {
    const disciplines = Object.entries(document.roles ?? {}).map(([discId, role]) => ({
        DDMID: ddmId,
        DisciplineID: Number(discId),
        DocumentID: document.id,
        Role: role != null ? String(role) : '',
    }));
    return {
        BookSequenceNumber: document.bookSequenceNumber ?? 1,
        DDMID: ddmId,
        Discipline: document.disciplineName || String(disciplines[0]?.DisciplineID ?? ''),
        disciplines,
        DocMetaData: null,
        DocumentID: document.id,
        DocumentNumber: document.documentNumber,
        DocumentStatus: document.documentStatus === 'Active' ? 2 : 1,
        KPODocumentNumber: document.kpoDocumentNumber ?? '',
        ParentBookDocNum: document.parentBookDocumentNumber ?? null,
        Title: document.documentTitle,
    };
}


/***/ }

}]);
//# sourceMappingURL=api-mocks.js.map