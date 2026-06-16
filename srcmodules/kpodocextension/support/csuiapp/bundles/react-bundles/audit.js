"use strict";
(Object(typeof self !== 'undefined' ? self : this)["webpackChunkkpodocextension_bundles_react_app"] = Object(typeof self !== 'undefined' ? self : this)["webpackChunkkpodocextension_bundles_react_app"] || []).push([["audit"],{

/***/ "./src/entities/audit/api/audit-api.ts"
/*!*********************************************!*\
  !*** ./src/entities/audit/api/audit-api.ts ***!
  \*********************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   getAuditList: () => (/* binding */ getAuditList)
/* harmony export */ });
/* harmony import */ var _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! @shared/config/endpoints */ "./src/shared/config/endpoints.ts");

const pickString = (obj, ...keys) => {
    for (const k of keys) {
        const v = obj[k];
        if (v != null)
            return String(v);
    }
    return undefined;
};
const pickNumber = (obj, ...keys) => {
    for (const k of keys) {
        const v = obj[k];
        if (v != null && v !== '') {
            const n = Number(v);
            if (!Number.isNaN(n))
                return n;
        }
    }
    return undefined;
};
function mapAuditItem(item) {
    return {
        AuditID: pickNumber(item, 'AuditID', 'auditId', 'ID', 'id') ?? 0,
        ObjectID: pickNumber(item, 'ObjectID', 'objectId') ?? 0,
        ObjectType: pickNumber(item, 'ObjectType', 'objectType') ?? 0,
        ObjectTypeName: pickString(item, 'ObjectTypeName', 'objectTypeName') ?? '',
        DDMID: pickNumber(item, 'DDMID', 'ddmId') ?? null,
        ProjectID: pickNumber(item, 'ProjectID', 'projectId') ?? 0,
        ProjectCode: pickString(item, 'ProjectCode', 'projectCode') ?? null,
        ProjectName: pickString(item, 'ProjectName', 'projectName') ?? '',
        ContractorID: pickNumber(item, 'ContractorID', 'contractorId') ?? null,
        ContractorCode: pickString(item, 'ContractorCode', 'contractorCode') ?? null,
        ContractorName: pickString(item, 'ContractorName', 'contractorName') ?? null,
        ContractID: pickNumber(item, 'ContractID', 'contractId') ?? null,
        ContractCode: pickString(item, 'ContractCode', 'contractCode') ?? null,
        ContractName: pickString(item, 'ContractName', 'contractName') ?? null,
        DocumentID: pickNumber(item, 'DocumentID', 'documentId') ?? null,
        DocumentNumber: pickString(item, 'DocumentNumber', 'documentNumber') ?? null,
        KPODocumentNumber: pickString(item, 'KPODocumentNumber', 'kpoDocumentNumber') ?? null,
        DocumentTitle: pickString(item, 'DocumentTitle', 'documentTitle') ?? null,
        DisciplineID: pickNumber(item, 'DisciplineID', 'disciplineId') ?? null,
        DisciplineName: pickString(item, 'DisciplineName', 'disciplineName') ?? null,
        GroupID: pickNumber(item, 'GroupID', 'groupId') ?? null,
        UserID: pickNumber(item, 'UserID', 'userId') ?? 0,
        UserLogin: pickString(item, 'UserLogin', 'userLogin') ?? '',
        UserName: pickString(item, 'UserName', 'userName') ?? '',
        Action: pickString(item, 'Action', 'action') ?? '',
        AttrName: pickString(item, 'AttrName', 'attrName') ?? '',
        Date: pickString(item, 'Date', 'date') ?? '',
        IsUserID: pickNumber(item, 'IsUserID', 'isUserId') ?? 0,
        OldValue: (item['OldValue'] ?? item['oldValue'] ?? null),
        NewValue: (item['NewValue'] ?? item['newValue'] ?? null),
    };
}
function buildAuditFilters(filters) {
    const result = {};
    if (filters.ObjectType != null) {
        result.ObjectType = String(filters.ObjectType);
    }
    if (filters.ProjectID != null) {
        result.ProjectID = String(filters.ProjectID);
    }
    if (filters.DateFrom || filters.DateTo) {
        result.Date = {
            ...(filters.DateFrom ? { from: filters.DateFrom } : {}),
            ...(filters.DateTo ? { to: filters.DateTo } : {}),
        };
    }
    return result;
}
function buildAuditParams(filters) {
    console.log("filters", filters);
    return {
        pagination: JSON.stringify({
            pageNumber: filters.pageNumber ?? 1,
            pageSize: filters.pageSize ?? 50,
        }),
        filters: JSON.stringify(buildAuditFilters(filters)),
    };
}
function emptyAuditResponse() {
    return {
        results: {
            data: [],
            totalCount: 0,
        },
    };
}
async function getAuditList(apiClient, filters = {}) {
    try {
        const ep = _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINTS[_shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.AUDIT_LIST];
        const params = buildAuditParams(filters);
        const response = await apiClient.get(ep.path, params);
        if (!response || typeof response === 'string' || !response.results) {
            return emptyAuditResponse();
        }
        const data = response.results.data?.map(mapAuditItem) ?? [];
        return {
            results: {
                data,
                totalCount: response.results.totalCount ??
                    data.length,
            },
        };
    }
    catch (error) {
        console.error('Audit Request Failed:', error);
        return emptyAuditResponse();
    }
}


/***/ },

/***/ "./src/entities/audit/api/hooks.ts"
/*!*****************************************!*\
  !*** ./src/entities/audit/api/hooks.ts ***!
  \*****************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   useAuditList: () => (/* binding */ useAuditList)
/* harmony export */ });
/* harmony import */ var _tanstack_react_query__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! @tanstack/react-query */ "./node_modules/@tanstack/react-query/build/modern/useQuery.js");
/* harmony import */ var _shared_api_query_client__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @shared/api/query-client */ "./src/shared/api/query-client.tsx");
/* harmony import */ var _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @shared/config/endpoints */ "./src/shared/config/endpoints.ts");
/* harmony import */ var _audit_api__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! ./audit-api */ "./src/entities/audit/api/audit-api.ts");




function useAuditList(filters = {}) {
    const apiClient = (0,_shared_api_query_client__WEBPACK_IMPORTED_MODULE_1__.useApiClient)();
    return (0,_tanstack_react_query__WEBPACK_IMPORTED_MODULE_0__.useQuery)({
        queryKey: [
            _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_2__.API_ENDPOINT_IDS.AUDIT_LIST,
            JSON.stringify(filters),
        ],
        queryFn: () => (0,_audit_api__WEBPACK_IMPORTED_MODULE_3__.getAuditList)(apiClient, filters),
        staleTime: 0,
    });
}


/***/ },

/***/ "./src/entities/audit/api/types.ts"
/*!*****************************************!*\
  !*** ./src/entities/audit/api/types.ts ***!
  \*****************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   AuditObjectType: () => (/* binding */ AuditObjectType)
/* harmony export */ });
var AuditObjectType;
(function (AuditObjectType) {
    AuditObjectType[AuditObjectType["Matrix"] = 1] = "Matrix";
    AuditObjectType[AuditObjectType["Document"] = 2] = "Document";
    AuditObjectType[AuditObjectType["Discipline"] = 3] = "Discipline";
})(AuditObjectType || (AuditObjectType = {}));


/***/ },

/***/ "./src/entities/audit/index.ts"
/*!*************************************!*\
  !*** ./src/entities/audit/index.ts ***!
  \*************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   useAuditList: () => (/* reexport safe */ _api_hooks__WEBPACK_IMPORTED_MODULE_0__.useAuditList)
/* harmony export */ });
/* harmony import */ var _api_hooks__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./api/hooks */ "./src/entities/audit/api/hooks.ts");



/***/ },

/***/ "./src/entities/audit/ui/audit-formatters.tsx"
/*!****************************************************!*\
  !*** ./src/entities/audit/ui/audit-formatters.tsx ***!
  \****************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   formatDate: () => (/* binding */ formatDate),
/* harmony export */   formatValue: () => (/* binding */ formatValue),
/* harmony export */   renderValue: () => (/* binding */ renderValue)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_icons__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/icons */ "./node_modules/@chakra-ui/icons/dist/esm/Minus.mjs");



const renderValue = (value) => {
    if (value == null || value === '' || value === '-') {
        return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_icons__WEBPACK_IMPORTED_MODULE_2__.MinusIcon, { boxSize: 3.5, color: "gray.400" }) }));
    }
    return String(value);
};
const formatDate = (iso) => {
    if (!iso)
        return renderValue(null);
    return String(new Date(iso).toLocaleString());
};
const formatValue = (value) => {
    if (value == null) {
        return renderValue(null);
    }
    if (typeof value === 'string') {
        try {
            const parsed = JSON.parse(value);
            if (typeof parsed === 'object' && parsed !== null) {
                value = parsed;
            }
            else {
                return renderValue(value);
            }
        }
        catch {
            return renderValue(value);
        }
    }
    if (typeof value === 'object') {
        const v = value;
        return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { whiteSpace: "pre-line", children: Object.entries(v).map(([key, val]) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { children: [key, ": ", String(val ?? '-')] }, key))) }));
    }
    return renderValue(value);
};


/***/ },

/***/ "./src/widgets/ddm-audit/index.ts"
/*!****************************************!*\
  !*** ./src/widgets/ddm-audit/index.ts ***!
  \****************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   AuditView: () => (/* reexport safe */ _ui_AuditView__WEBPACK_IMPORTED_MODULE_0__.AuditView)
/* harmony export */ });
/* harmony import */ var _ui_AuditView__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./ui/AuditView */ "./src/widgets/ddm-audit/ui/AuditView.tsx");



/***/ },

/***/ "./src/widgets/ddm-audit/lib/audit-layout.ts"
/*!***************************************************!*\
  !*** ./src/widgets/ddm-audit/lib/audit-layout.ts ***!
  \***************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   AUDIT_TABLE_BODY_MAX_H: () => (/* binding */ AUDIT_TABLE_BODY_MAX_H),
/* harmony export */   AUDIT_WIDGET_SCROLL_MAX_H: () => (/* binding */ AUDIT_WIDGET_SCROLL_MAX_H)
/* harmony export */ });
/** Макс. высота прокручиваемой области контента в карточках виджетов (кроме шапки карточки). */
const AUDIT_WIDGET_SCROLL_MAX_H = 'min(320px, 38vh)';
/** Макс. высота области таблицы Current DDMs (пагинация снаружи скролла). */
const AUDIT_TABLE_BODY_MAX_H = 'min(360px, 42vh)';


/***/ },

/***/ "./src/widgets/ddm-audit/ui/AuditListFilters.tsx"
/*!*******************************************************!*\
  !*** ./src/widgets/ddm-audit/ui/AuditListFilters.tsx ***!
  \*******************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   AuditListFilters: () => (/* binding */ AuditListFilters)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/button/icon-button.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/grid/simple-grid.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/input/input.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/typography/text.mjs");
/* harmony import */ var _chakra_ui_icons__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! @chakra-ui/icons */ "./node_modules/@chakra-ui/icons/dist/esm/Close.mjs");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");




const AuditListFilters = ({ filters, onFilterChange, }) => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_7__.useT)();
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { p: 4, borderRadius: "lg", borderWidth: 1, bg: "gray.50", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Text, { fontSize: "sm", fontWeight: "600", mb: 3, children: t('ddmFilters') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.SimpleGrid, { columns: { base: 1, md: 2, lg: 4 }, spacing: 4, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Text, { fontSize: "xs", mb: 1, children: t('labelDateFrom') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { position: "relative", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Input, { type: "date", size: "sm", value: filters.DateFrom ?? '', onChange: (e) => onFilterChange('DateFrom', e.target.value) }), filters.DateFrom && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.IconButton, { "aria-label": "reset", size: "xs", icon: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_icons__WEBPACK_IMPORTED_MODULE_6__.CloseIcon, {}), position: "absolute", right: 1, top: "50%", transform: "translateY(-50%)", onClick: () => onFilterChange('DateFrom', '') }))] })] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Text, { fontSize: "xs", mb: 1, children: t('labelDateTo') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { position: "relative", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Input, { type: "date", size: "sm", value: filters.DateTo ?? '', onChange: (e) => onFilterChange('DateTo', e.target.value) }), filters.DateTo && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.IconButton, { "aria-label": "reset", size: "xs", icon: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_icons__WEBPACK_IMPORTED_MODULE_6__.CloseIcon, {}), position: "absolute", right: 1, top: "50%", transform: "translateY(-50%)", onClick: () => onFilterChange('DateTo', '') }))] })] })] })] }));
};


/***/ },

/***/ "./src/widgets/ddm-audit/ui/AuditView.tsx"
/*!************************************************!*\
  !*** ./src/widgets/ddm-audit/ui/AuditView.tsx ***!
  \************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   AuditView: () => (/* binding */ AuditView)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! react */ "./node_modules/react/index.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1___default = /*#__PURE__*/__webpack_require__.n(react__WEBPACK_IMPORTED_MODULE_1__);
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/stack/stack.mjs");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");
/* harmony import */ var _app_store_appStore__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @app/store/appStore */ "./src/app/store/appStore.ts");
/* harmony import */ var _currentAuditTable__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! ./currentAuditTable */ "./src/widgets/ddm-audit/ui/currentAuditTable/index.ts");
/* harmony import */ var _AuditListFilters__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! ./AuditListFilters */ "./src/widgets/ddm-audit/ui/AuditListFilters.tsx");







const Audit_SIDEBAR_WIDTH = '220px';
const TAB_MAP = {
    matrix: { label: 'auditMatrix', type: 1 },
    document: { label: 'auditDocument', type: 2 },
    discipline: { label: 'auditDiscipline', type: 3 },
};
const AUDIT_SIDEBAR_ITEMS = [
    { id: 'matrix', labelKey: 'auditMatrix' },
    { id: 'document', labelKey: 'auditDocument' },
    { id: 'discipline', labelKey: 'auditDiscipline' },
];
const AuditView = ({ onDdmSelect }) => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_4__.useT)();
    const ProjectID = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_5__.useAppStore)((s) => s.scope?.project);
    const activeTab = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_5__.useAppStore)((s) => s.auditUi.activeTab);
    const setAuditActiveTab = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_5__.useAppStore)((s) => s.setAuditActiveTab);
    (0,react__WEBPACK_IMPORTED_MODULE_1__.useEffect)(() => {
        if (ProjectID) {
            setAuditActiveTab('discipline');
        }
        else {
            setAuditActiveTab('matrix');
        }
    }, [ProjectID, setAuditActiveTab]);
    const currentConfig = TAB_MAP[activeTab] || TAB_MAP.matrix;
    const [filters, setFilters] = (0,react__WEBPACK_IMPORTED_MODULE_1__.useState)({});
    const handleFilterChange = (key, value) => {
        setFilters((prev) => ({
            ...prev,
            [key]: value || undefined,
        }));
    };
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Stack, { spacing: 4, direction: { base: 'column', md: 'row' }, align: "flex-start", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { p: 4, borderRadius: "md", w: Audit_SIDEBAR_WIDTH, flexShrink: 0, bg: "white", borderWidth: "1px", borderColor: "gray.200", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Stack, { direction: "column", gap: 2, children: AUDIT_SIDEBAR_ITEMS.map((item) => {
                            const isSelected = item.id === activeTab;
                            return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { p: 2, borderRadius: "md", cursor: "pointer", bg: isSelected ? 'blue.50' : 'gray.50', borderWidth: "1px", borderColor: isSelected ? 'blue.500' : 'gray.200', onClick: () => setAuditActiveTab(item.id), children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { fontSize: "sm", fontWeight: isSelected ? 600 : 400, color: isSelected ? 'blue.700' : 'gray.500', children: t(item.labelKey) }) }, item.id));
                        }) }) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { flex: 1, minW: 0, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_AuditListFilters__WEBPACK_IMPORTED_MODULE_7__.AuditListFilters, { filters: filters, onFilterChange: handleFilterChange }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_currentAuditTable__WEBPACK_IMPORTED_MODULE_6__.CurrentAuditTable, { objectType: currentConfig.type, filters: filters, onDdmSelect: onDdmSelect }, activeTab)] })] }) }));
};


/***/ },

/***/ "./src/widgets/ddm-audit/ui/currentAuditTable/currentAuditTable.tsx"
/*!**************************************************************************!*\
  !*** ./src/widgets/ddm-audit/ui/currentAuditTable/currentAuditTable.tsx ***!
  \**************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   CurrentAuditTable: () => (/* binding */ CurrentAuditTable)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! react */ "./node_modules/react/index.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1___default = /*#__PURE__*/__webpack_require__.n(react__WEBPACK_IMPORTED_MODULE_1__);
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/table/table.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/table/tbody.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/table/td.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/table/th.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/table/thead.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/table/tr.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_9__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/typography/text.mjs");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_10__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");
/* harmony import */ var _shared_ui__WEBPACK_IMPORTED_MODULE_11__ = __webpack_require__(/*! @shared/ui */ "./src/shared/ui/index.ts");
/* harmony import */ var _entities_audit__WEBPACK_IMPORTED_MODULE_12__ = __webpack_require__(/*! @entities/audit */ "./src/entities/audit/index.ts");
/* harmony import */ var _entities_audit_api_types__WEBPACK_IMPORTED_MODULE_13__ = __webpack_require__(/*! @entities/audit/api/types */ "./src/entities/audit/api/types.ts");
/* harmony import */ var _app_store_appStore__WEBPACK_IMPORTED_MODULE_14__ = __webpack_require__(/*! @app/store/appStore */ "./src/app/store/appStore.ts");
/* harmony import */ var _lib_audit_layout__WEBPACK_IMPORTED_MODULE_15__ = __webpack_require__(/*! ../../lib/audit-layout */ "./src/widgets/ddm-audit/lib/audit-layout.ts");
/* harmony import */ var _currentAuditTableSkeleton__WEBPACK_IMPORTED_MODULE_16__ = __webpack_require__(/*! ./currentAuditTableSkeleton */ "./src/widgets/ddm-audit/ui/currentAuditTable/currentAuditTableSkeleton.tsx");
/* harmony import */ var _entities_audit_ui_audit_formatters__WEBPACK_IMPORTED_MODULE_17__ = __webpack_require__(/*! @entities/audit/ui/audit-formatters */ "./src/entities/audit/ui/audit-formatters.tsx");











const CurrentAuditTable = ({ filters, onDdmSelect, objectType, }) => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_10__.useT)();
    const ProjectID = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_14__.useAppStore)((s) => s.scope?.project);
    const page = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_14__.useAppStore)((s) => s.auditUi.history.page);
    const pageSize = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_14__.useAppStore)((s) => s.auditUi.history.pageSize);
    const setAuditPagination = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_14__.useAppStore)((s) => s.setAuditPagination);
    (0,react__WEBPACK_IMPORTED_MODULE_1__.useEffect)(() => {
        setAuditPagination('history', { page: 1 });
    }, [objectType, setAuditPagination]);
    const finalFilters = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => {
        return {
            ...filters,
            ObjectType: objectType,
            ProjectID: ProjectID ? Number(ProjectID) : undefined,
            pageNumber: page,
            pageSize: pageSize,
        };
    }, [filters, ProjectID, page, pageSize]);
    const { data, isLoading, error } = (0,_entities_audit__WEBPACK_IMPORTED_MODULE_12__.useAuditList)(finalFilters);
    const rows = data?.results.data ?? [];
    const totalCount = data?.results.totalCount ?? 0;
    const handleRowClick = (row) => {
        if (!onDdmSelect)
            return;
        onDdmSelect({
            ddmId: row.ObjectID,
            project: String(row.ProjectID),
        });
    };
    if (error) {
        return (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_9__.Text, { color: "red.500", children: t('messageError') });
    }
    const isDiscipline = objectType === _entities_audit_api_types__WEBPACK_IMPORTED_MODULE_13__.AuditObjectType.Discipline;
    const dynamicColumnLabel = isDiscipline
        ? t('auditDiscipline')
        : t('ddmContractorName');
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { borderWidth: 1, borderRadius: "md", p: 4, bg: "white", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { maxH: _lib_audit_layout__WEBPACK_IMPORTED_MODULE_15__.AUDIT_WIDGET_SCROLL_MAX_H, overflow: "auto", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Table, { size: "sm", variant: "simple", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_7__.Thead, { position: "sticky", top: 0, bg: "gray.50", zIndex: 1, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_8__.Tr, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Th, { children: t('ddmProjectName') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Th, { children: t('ddmUserName') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Th, { children: t('ddmAction') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Th, { children: t('ddmAttribute') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Th, { children: dynamicColumnLabel }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Th, { children: t('reportsDate') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Th, { children: t('oldValue') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Th, { children: t('newValue') })] }) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Tbody, { children: isLoading ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_currentAuditTableSkeleton__WEBPACK_IMPORTED_MODULE_16__.CurrentAuditTableSkeleton, {})) : rows.length === 0 ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_8__.Tr, { children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Td, { colSpan: 5, textAlign: "center", children: t('noData') }) })) : (rows.map((row) => {
                                const oldValue = row.OldValue ?? '-';
                                const newValue = row.NewValue ?? '-';
                                const dynamicValue = isDiscipline
                                    ? row.DisciplineName
                                    : row.ContractorName ?? '-';
                                return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_8__.Tr, { _hover: { bg: 'gray.50' }, onClick: () => handleRowClick(row), cursor: onDdmSelect ? 'pointer' : 'default', children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Td, { children: (0,_entities_audit_ui_audit_formatters__WEBPACK_IMPORTED_MODULE_17__.renderValue)(row.ProjectName) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Td, { children: (0,_entities_audit_ui_audit_formatters__WEBPACK_IMPORTED_MODULE_17__.renderValue)(row.UserName) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Td, { children: (0,_entities_audit_ui_audit_formatters__WEBPACK_IMPORTED_MODULE_17__.renderValue)(row.Action) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Td, { children: (0,_entities_audit_ui_audit_formatters__WEBPACK_IMPORTED_MODULE_17__.renderValue)(row.AttrName) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Td, { children: (0,_entities_audit_ui_audit_formatters__WEBPACK_IMPORTED_MODULE_17__.renderValue)(dynamicValue) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Td, { children: (0,_entities_audit_ui_audit_formatters__WEBPACK_IMPORTED_MODULE_17__.renderValue)((0,_entities_audit_ui_audit_formatters__WEBPACK_IMPORTED_MODULE_17__.formatDate)(row.Date)) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Td, { fontSize: "xs", children: (0,_entities_audit_ui_audit_formatters__WEBPACK_IMPORTED_MODULE_17__.formatValue)(oldValue) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Td, { fontSize: "xs", children: (0,_entities_audit_ui_audit_formatters__WEBPACK_IMPORTED_MODULE_17__.formatValue)(newValue) })] }, row.AuditID));
                            })) })] }) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { mt: 3, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_shared_ui__WEBPACK_IMPORTED_MODULE_11__.ListPagination, { currentPage: page, totalCount: totalCount, pageSize: pageSize, onPageChange: (p) => setAuditPagination('history', { page: p }), onPageSizeChange: (s) => setAuditPagination('history', { pageSize: s, page: 1 }) }) })] }));
};


/***/ },

/***/ "./src/widgets/ddm-audit/ui/currentAuditTable/currentAuditTableSkeleton.tsx"
/*!**********************************************************************************!*\
  !*** ./src/widgets/ddm-audit/ui/currentAuditTable/currentAuditTableSkeleton.tsx ***!
  \**********************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   CurrentAuditTableSkeleton: () => (/* binding */ CurrentAuditTableSkeleton)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/skeleton/skeleton.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/table/td.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/table/tr.mjs");


const SKELETON_ROWS = 6;
const COLS = 7;
const SKELETON_CELL_WIDTHS = ['90%', '75%', '70%', '70%', '50px', '70px', '40px'];
/** Фрагмент строк скелетона для вставки в Tbody CurrentAuditTable. */
function CurrentAuditTableSkeleton() {
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.Fragment, { children: Array.from({ length: SKELETON_ROWS }).map((_, i) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Tr, { children: Array.from({ length: COLS }).map((_, j) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Td, { py: 2, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Skeleton, { height: "16px", width: SKELETON_CELL_WIDTHS[j], maxW: "100%" }) }, j))) }, i))) }));
}


/***/ },

/***/ "./src/widgets/ddm-audit/ui/currentAuditTable/index.ts"
/*!*************************************************************!*\
  !*** ./src/widgets/ddm-audit/ui/currentAuditTable/index.ts ***!
  \*************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   CurrentAuditTable: () => (/* reexport safe */ _currentAuditTable__WEBPACK_IMPORTED_MODULE_0__.CurrentAuditTable),
/* harmony export */   CurrentAuditTableSkeleton: () => (/* reexport safe */ _currentAuditTableSkeleton__WEBPACK_IMPORTED_MODULE_1__.CurrentAuditTableSkeleton)
/* harmony export */ });
/* harmony import */ var _currentAuditTable__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./currentAuditTable */ "./src/widgets/ddm-audit/ui/currentAuditTable/currentAuditTable.tsx");
/* harmony import */ var _currentAuditTableSkeleton__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! ./currentAuditTableSkeleton */ "./src/widgets/ddm-audit/ui/currentAuditTable/currentAuditTableSkeleton.tsx");




/***/ }

}]);
//# sourceMappingURL=audit.js.map