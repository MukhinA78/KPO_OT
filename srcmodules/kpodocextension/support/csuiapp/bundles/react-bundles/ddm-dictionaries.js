"use strict";
(Object(typeof self !== 'undefined' ? self : this)["webpackChunkkpodocextension_bundles_react_app"] = Object(typeof self !== 'undefined' ? self : this)["webpackChunkkpodocextension_bundles_react_app"] || []).push([["ddm-dictionaries"],{

/***/ "./src/widgets/ddm-dictionaries/ui/dictionary-table/DictionaryTable.module.css"
/*!*************************************************************************************!*\
  !*** ./src/widgets/ddm-dictionaries/ui/dictionary-table/DictionaryTable.module.css ***!
  \*************************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   "default": () => (__WEBPACK_DEFAULT_EXPORT__)
/* harmony export */ });
// extracted by mini-css-extract-plugin
/* harmony default export */ const __WEBPACK_DEFAULT_EXPORT__ = ({"bar":"SZ3frEYZG1RRMkjjlMoE","barPlaceholder":"gqOsVOUHFt8b2zghD9ic","badge":"R02XBa0Cdi8MQWDB4zbT","badgeInfo":"AX7W4FqNxxyCA5O0Gnue","badgeWarning":"fm3LgpXUl0Ag5PrKJSKN","badgeSuccess":"EzHB5z3Urfrz2fTkc55c","badgeDanger":"QASv3Gr3Y0HSUwRv7KTF","table":"BPsGDniDQ_jYETYeLjEt","headerRow":"QMJd2yxooiEjhJeNE4ta","th":"YHjW_iuvUN8jGIQi5sLq","thStickyFilters":"lD9IVpowtXa5GKi21NRo","thFilter":"leL90aerPWuXOSJd0tFV","thFilterRight":"zONvrzyY4hliYFyat7Pq","thActions":"PNPBp4TZ11tJH79W0O_2","thSortable":"BG7An2qZ7bhZQ1N4QkAk","thSortContent":"cF4yL7Ac7ND5nGODuJW1","sortIcon":"H8x6LCGu7lpvz6HtB1uc","row":"Yl3jsNlymaDhy8cN4WqG","rowEven":"bfVYEXPyZWoFGDqUUTHD","rowOdd":"EmAraCRnLn0zLF1oBndH","rowSelected":"HEblCjqbOihnqNDd9tLI","cell":"sek1FcMAInb_nHeemZX_","cellNoWrap":"b68yP4PCtKp14MeE2Bm3","cellBorderRight":"HAndx3qptrISPLrCbVfn","cellEmpty":"cGR1j2z0BehtIL943I8n","cellActions":"LTM_CKWavRD7C7Ivb4IY","actionsWrap":"oAg1XtEB8hpuIN53wwLT","cellItalic":"S67C4ngmyKZstD9PBwAp","skeletonBar":"BsAiBfF_3OPk40ZNMrLj","skeletonBarW40":"G7BpAFCi_VG2wITOUuqL","skeletonBarW200":"s99KvO6OUIMrsI50GFdk","skeletonBarW120":"ceWfDqy3vzxCfMUgrEnO","skeletonBarAction":"qppEUZIMuD_q5JU3GZE_","iconSm":"AuhMJCjl00_gzi8aBLEv","iconAction":"ibCgJanIT4SlsIFTw_bi"});

/***/ },

/***/ "./src/entities/dictionaries/discipline/index.ts"
/*!*******************************************************!*\
  !*** ./src/entities/dictionaries/discipline/index.ts ***!
  \*******************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DisciplineSelect: () => (/* reexport safe */ _references_discipline__WEBPACK_IMPORTED_MODULE_0__.DisciplineSelect),
/* harmony export */   REFERENCE_DISCIPLINE_CONFIG: () => (/* reexport safe */ _references_discipline__WEBPACK_IMPORTED_MODULE_0__.REFERENCE_DISCIPLINE_CONFIG)
/* harmony export */ });
/* harmony import */ var _references_discipline__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ../references/discipline */ "./src/entities/dictionaries/references/discipline/index.ts");



/***/ },

/***/ "./src/entities/dictionaries/matrix-status/index.ts"
/*!**********************************************************!*\
  !*** ./src/entities/dictionaries/matrix-status/index.ts ***!
  \**********************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   REFERENCE_MATRIX_STATUS_CONFIG: () => (/* reexport safe */ _references_matrix_status__WEBPACK_IMPORTED_MODULE_0__.REFERENCE_MATRIX_STATUS_CONFIG)
/* harmony export */ });
/* harmony import */ var _references_matrix_status__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ../references/matrix-status */ "./src/entities/dictionaries/references/matrix-status/index.ts");



/***/ },

/***/ "./src/entities/dictionaries/references/discipline/config.ts"
/*!*******************************************************************!*\
  !*** ./src/entities/dictionaries/references/discipline/config.ts ***!
  \*******************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   REFERENCE_DISCIPLINE_CONFIG: () => (/* binding */ REFERENCE_DISCIPLINE_CONFIG)
/* harmony export */ });
/* harmony import */ var _core_lib_constants__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ../../core/lib/constants */ "./src/entities/dictionaries/core/lib/constants.ts");

const REFERENCE_DISCIPLINE_CONFIG = {
    tableName: _core_lib_constants__WEBPACK_IMPORTED_MODULE_0__.DICTIONARY_TABLE_NAMES.DISCIPLINE_ENGINEERS,
    labelKey: 'labelDisciplines',
    placeholderKey: 'ddmDiscipline',
};


/***/ },

/***/ "./src/entities/dictionaries/references/discipline/index.ts"
/*!******************************************************************!*\
  !*** ./src/entities/dictionaries/references/discipline/index.ts ***!
  \******************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DisciplineSelect: () => (/* reexport safe */ _ui_DisciplineSelect__WEBPACK_IMPORTED_MODULE_0__.DisciplineSelect),
/* harmony export */   REFERENCE_DISCIPLINE_CONFIG: () => (/* reexport safe */ _config__WEBPACK_IMPORTED_MODULE_1__.REFERENCE_DISCIPLINE_CONFIG)
/* harmony export */ });
/* harmony import */ var _ui_DisciplineSelect__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./ui/DisciplineSelect */ "./src/entities/dictionaries/references/discipline/ui/DisciplineSelect.tsx");
/* harmony import */ var _config__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! ./config */ "./src/entities/dictionaries/references/discipline/config.ts");




/***/ },

/***/ "./src/entities/dictionaries/references/discipline/ui/DisciplineSelect.tsx"
/*!*********************************************************************************!*\
  !*** ./src/entities/dictionaries/references/discipline/ui/DisciplineSelect.tsx ***!
  \*********************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DisciplineSelect: () => (/* binding */ DisciplineSelect)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _core_ui_DictionarySelect__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! ../../../core/ui/DictionarySelect */ "./src/entities/dictionaries/core/ui/DictionarySelect.tsx");
/* harmony import */ var _core_lib_constants__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! ../../../core/lib/constants */ "./src/entities/dictionaries/core/lib/constants.ts");



/** Селект справочника «Дисциплина». */
const DisciplineSelect = (props) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_core_ui_DictionarySelect__WEBPACK_IMPORTED_MODULE_1__.DictionarySelect, { dictionaryName: _core_lib_constants__WEBPACK_IMPORTED_MODULE_2__.DICTIONARY_TABLE_NAMES.DISCIPLINE_ENGINEERS, ...props }));


/***/ },

/***/ "./src/entities/dictionaries/references/matrix-status/config.ts"
/*!**********************************************************************!*\
  !*** ./src/entities/dictionaries/references/matrix-status/config.ts ***!
  \**********************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   REFERENCE_MATRIX_STATUS_CONFIG: () => (/* binding */ REFERENCE_MATRIX_STATUS_CONFIG)
/* harmony export */ });
/* harmony import */ var _core_lib_constants__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ../../core/lib/constants */ "./src/entities/dictionaries/core/lib/constants.ts");

const REFERENCE_MATRIX_STATUS_CONFIG = {
    tableName: _core_lib_constants__WEBPACK_IMPORTED_MODULE_0__.DICTIONARY_TABLE_NAMES.MATRIX_STATUSES,
    labelKey: 'labelMatrixStatus',
    placeholderKey: 'ddmStatus',
};


/***/ },

/***/ "./src/entities/dictionaries/references/matrix-status/index.ts"
/*!*********************************************************************!*\
  !*** ./src/entities/dictionaries/references/matrix-status/index.ts ***!
  \*********************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   REFERENCE_MATRIX_STATUS_CONFIG: () => (/* reexport safe */ _config__WEBPACK_IMPORTED_MODULE_0__.REFERENCE_MATRIX_STATUS_CONFIG)
/* harmony export */ });
/* harmony import */ var _config__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./config */ "./src/entities/dictionaries/references/matrix-status/config.ts");



/***/ },

/***/ "./src/features/dictionary/create/index.ts"
/*!*************************************************!*\
  !*** ./src/features/dictionary/create/index.ts ***!
  \*************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   CreateRecordModal: () => (/* reexport safe */ _ui_CreateRecordModal__WEBPACK_IMPORTED_MODULE_0__.CreateRecordModal)
/* harmony export */ });
/* harmony import */ var _ui_CreateRecordModal__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./ui/CreateRecordModal */ "./src/features/dictionary/create/ui/CreateRecordModal.tsx");
/**
 * Домен «Создание записи справочника»: модалка создания/редактирования записи.
 */



/***/ },

/***/ "./src/features/dictionary/create/ui/CreateRecordModal.tsx"
/*!*****************************************************************!*\
  !*** ./src/features/dictionary/create/ui/CreateRecordModal.tsx ***!
  \*****************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   CreateRecordModal: () => (/* binding */ CreateRecordModal)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! react */ "./node_modules/react/index.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1___default = /*#__PURE__*/__webpack_require__.n(react__WEBPACK_IMPORTED_MODULE_1__);
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/button/button.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/checkbox/checkbox.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/divider/divider.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/form-control/form-control.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/form-control/form-label.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/spinner/spinner.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/stack/stack.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_9__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/typography/text.mjs");
/* harmony import */ var _shared_ui__WEBPACK_IMPORTED_MODULE_10__ = __webpack_require__(/*! @shared/ui */ "./src/shared/ui/index.ts");
/* harmony import */ var _entities_dictionaries__WEBPACK_IMPORTED_MODULE_11__ = __webpack_require__(/*! @entities/dictionaries */ "./src/entities/dictionaries/index.ts");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_12__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");






function getEditableFields(attrsStructure) {
    return attrsStructure
        .filter((attr) => attr.InternalAttrName != null &&
        attr.InternalAttrName !== '' &&
        attr.IsAPrimaryKey !== 1)
        .sort((a, b) => (a.DisplayOrder ?? 0) - (b.DisplayOrder ?? 0));
}
function getDefaultValue(attr) {
    const type = (attr.InternalDataType ?? '').toLowerCase();
    if (attr.AttrDisplayType === -1)
        return false;
    if (type === 'integer' || type === 'number')
        return 0;
    return '';
}
function rowValueToFormValue(attr, raw) {
    if (raw == null || raw === '')
        return getDefaultValue(attr);
    if (attr.AttrDisplayType === -1)
        return Number(raw) === 1;
    if (typeof raw === 'number' || typeof raw === 'string')
        return raw;
    return String(raw);
}
const CreateRecordModal = ({ open, onClose, dictID, dictTableName, dictionaryDisplayName, editRecord, onSuccess, canSubmit = true, }) => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_12__.useT)();
    const isEdit = !!editRecord?.row && !!editRecord?.pk;
    const { data, isLoading: schemaLoading, error: schemaError } = (0,_entities_dictionaries__WEBPACK_IMPORTED_MODULE_11__.useDictionaryFormSchema)({
        dictID,
        dictTableName,
        enabled: open,
    });
    const createRecord = (0,_entities_dictionaries__WEBPACK_IMPORTED_MODULE_11__.useCreateDictionaryRecord)(dictID);
    const attrsStructure = data?.results?.attrsStructure ?? [];
    const editableFields = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => getEditableFields(attrsStructure), [attrsStructure]);
    const [values, setValues] = (0,react__WEBPACK_IMPORTED_MODULE_1__.useState)({});
    const initialValues = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => {
        const next = {};
        if (isEdit && editRecord?.row) {
            editableFields.forEach((attr) => {
                const key = attr.InternalAttrName;
                next[key] = rowValueToFormValue(attr, editRecord.row[key]);
            });
        }
        else {
            editableFields.forEach((attr) => {
                next[attr.InternalAttrName] = getDefaultValue(attr);
            });
        }
        return next;
    }, [editableFields, isEdit, editRecord?.row]);
    const currentValues = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => ({ ...initialValues, ...values }), [initialValues, values]);
    const setField = (0,react__WEBPACK_IMPORTED_MODULE_1__.useCallback)((name, value) => {
        setValues((prev) => ({ ...prev, [name]: value }));
    }, []);
    (0,react__WEBPACK_IMPORTED_MODULE_1__.useEffect)(() => {
        if (open)
            setValues({});
    }, [open]);
    const handleClose = (0,react__WEBPACK_IMPORTED_MODULE_1__.useCallback)(() => {
        if (!createRecord.isPending) {
            setValues({});
            onClose();
        }
    }, [onClose, createRecord.isPending]);
    const handleSubmit = (0,react__WEBPACK_IMPORTED_MODULE_1__.useCallback)((e) => {
        if (!canSubmit)
            return;
        e.preventDefault();
        const recordId = isEdit && editRecord ? editRecord.row[editRecord.pk] : undefined;
        const payload = {
            dictID,
            dictTableName,
            ...(recordId != null && { pkValue: recordId }),
            values: currentValues,
            editableFieldsSchema: editableFields,
        };
        createRecord.mutate(payload, {
            onSuccess: () => {
                onSuccess?.();
                onClose();
                setValues({});
            },
        });
    }, [dictID, dictTableName, isEdit, editRecord, currentValues, editableFields, createRecord, onSuccess, onClose, canSubmit]);
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_shared_ui__WEBPACK_IMPORTED_MODULE_10__.Modal, { open: open, onClose: handleClose, "aria-labelledby": "create-record-title", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_8__.Stack, { spacing: 4, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_9__.Text, { id: "create-record-title", fontSize: "lg", fontWeight: "semibold", children: isEdit
                        ? dictionaryDisplayName
                            ? t('modalTitleEditDict', dictionaryDisplayName)
                            : t('modalTitleEdit')
                        : dictionaryDisplayName
                            ? t('modalTitleNewDict', dictionaryDisplayName)
                            : t('modalTitleNew') }), schemaLoading && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_8__.Stack, { direction: "row", align: "center", spacing: 2, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_7__.Spinner, { size: "sm" }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_9__.Text, { color: "gray.600", children: t('loadingSchema') })] })), schemaError && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_9__.Text, { fontSize: "sm", color: "red.500", children: [t('errorLoadSchema'), ": ", schemaError.message] })), !schemaLoading && !schemaError && editableFields.length === 0 && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_9__.Text, { color: "gray.600", children: t('noFieldsToInput') })), !schemaLoading && !schemaError && editableFields.length > 0 && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("form", { onSubmit: handleSubmit, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_8__.Stack, { spacing: 3, children: [editableFields.map((attr) => {
                                const key = attr.InternalAttrName;
                                const label = attr.DisplayAttrName ?? key;
                                const required = attr.IsRequired === 1;
                                const type = (attr.InternalDataType ?? '').toLowerCase();
                                const isCheckbox = attr.AttrDisplayType === -1;
                                if (isCheckbox) {
                                    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_8__.Stack, { direction: "row", align: "center", spacing: 2, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Checkbox, { id: key, isChecked: Boolean(currentValues[key]), onChange: (e) => setField(key, e.target.checked) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.FormLabel, { htmlFor: key, mb: 0, fontSize: "sm", color: "gray.600", children: label })] }, key));
                                }
                                if (type === 'integer' || type === 'number') {
                                    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.FormControl, { isRequired: required, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.FormLabel, { htmlFor: key, fontSize: "sm", color: "gray.600", children: [label, required && ' *'] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_shared_ui__WEBPACK_IMPORTED_MODULE_10__.DdmInputNumber, { id: key, value: currentValues[key], onChange: (e) => setField(key, e.target.valueAsNumber ?? 0) })] }, key));
                                }
                                return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.FormControl, { isRequired: required, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.FormLabel, { htmlFor: key, fontSize: "sm", color: "gray.600", children: [label, required && ' *'] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_shared_ui__WEBPACK_IMPORTED_MODULE_10__.DdmInput, { id: key, value: String(currentValues[key] ?? ''), onChange: (e) => setField(key, e.target.value) })] }, key));
                            }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Divider, {}), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_8__.Stack, { direction: "row", justify: "flex-end", spacing: 2, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Button, { type: "button", variant: "ghost", colorScheme: "gray", onClick: handleClose, children: t('buttonCancel') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Button, { type: "submit", colorScheme: "blue", isLoading: createRecord.isPending, isDisabled: !canSubmit, children: createRecord.isPending ? t('buttonSaving') : isEdit ? t('buttonSave') : t('buttonCreate') })] })] }) }))] }) }));
};


/***/ },

/***/ "./src/features/dictionary/delete/index.ts"
/*!*************************************************!*\
  !*** ./src/features/dictionary/delete/index.ts ***!
  \*************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DeleteRecordDialog: () => (/* reexport safe */ _ui_DeleteRecordDialog__WEBPACK_IMPORTED_MODULE_0__.DeleteRecordDialog)
/* harmony export */ });
/* harmony import */ var _ui_DeleteRecordDialog__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./ui/DeleteRecordDialog */ "./src/features/dictionary/delete/ui/DeleteRecordDialog.tsx");
/**
 * Домен «Удаление записи справочника»: диалог подтверждения удаления.
 */



/***/ },

/***/ "./src/features/dictionary/delete/ui/DeleteRecordDialog.tsx"
/*!******************************************************************!*\
  !*** ./src/features/dictionary/delete/ui/DeleteRecordDialog.tsx ***!
  \******************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DeleteRecordDialog: () => (/* binding */ DeleteRecordDialog)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! react */ "./node_modules/react/index.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1___default = /*#__PURE__*/__webpack_require__.n(react__WEBPACK_IMPORTED_MODULE_1__);
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/button/button.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/modal/alert-dialog.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/modal/modal-body.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/modal/modal-footer.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/modal/modal-header.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/modal/modal-overlay.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/toast/use-toast.mjs");
/* harmony import */ var _entities_dictionaries__WEBPACK_IMPORTED_MODULE_9__ = __webpack_require__(/*! @entities/dictionaries */ "./src/entities/dictionaries/index.ts");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_10__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");
/* harmony import */ var _shared_contexts_portal_container__WEBPACK_IMPORTED_MODULE_11__ = __webpack_require__(/*! @shared/contexts/portal-container */ "./src/shared/contexts/portal-container.tsx");

/**
 * Диалог подтверждения удаления записи справочника.
 */





const DeleteRecordDialog = ({ isOpen, onClose, row, dictionaryId, dictTableName, primaryKey, onSuccess, canDelete = true, }) => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_10__.useT)();
    const toast = (0,_chakra_ui_react__WEBPACK_IMPORTED_MODULE_8__.useToast)();
    const cancelRef = (0,react__WEBPACK_IMPORTED_MODULE_1__.useRef)(null);
    const portalContainerRef = (0,_shared_contexts_portal_container__WEBPACK_IMPORTED_MODULE_11__.usePortalContainerRef)();
    const deleteRecord = (0,_entities_dictionaries__WEBPACK_IMPORTED_MODULE_9__.useDeleteDictionaryRecord)();
    const handleConfirm = () => {
        if (!canDelete)
            return;
        if (!row)
            return;
        const rawRecordId = row[primaryKey];
        if (rawRecordId == null || (typeof rawRecordId !== 'string' && typeof rawRecordId !== 'number')) {
            toast({
                title: t('messageError'),
                description: t('messageRecordIdNotFound'),
                status: 'error',
                isClosable: true,
            });
            onClose();
            return;
        }
        const recordId = rawRecordId;
        deleteRecord.mutate({
            dictionaryId,
            dictTableName,
            pk: primaryKey,
            recordId,
        }, {
            onSuccess: () => {
                toast({ title: t('messageRecordDeleted'), status: 'success', isClosable: true });
                onClose();
                onSuccess?.();
            },
            onError: (err) => {
                toast({
                    title: t('messageDeleteError'),
                    description: err.message,
                    status: 'error',
                    isClosable: true,
                });
            },
        });
    };
    const handleClose = () => {
        if (!deleteRecord.isPending)
            onClose();
    };
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.AlertDialog, { isOpen: isOpen, leastDestructiveRef: cancelRef, onClose: handleClose, isCentered: true, portalProps: portalContainerRef ? { containerRef: portalContainerRef } : undefined, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_7__.ModalOverlay, { children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.AlertDialogContent, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.ModalHeader, { fontSize: "lg", fontWeight: "semibold", children: t('deleteConfirmTitle') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.ModalBody, { children: t('deleteConfirmBody') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.ModalFooter, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Button, { ref: cancelRef, onClick: handleClose, isDisabled: deleteRecord.isPending, children: t('buttonCancel') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Button, { colorScheme: "red", onClick: handleConfirm, isLoading: deleteRecord.isPending, isDisabled: !canDelete, ml: 3, children: t('buttonDelete') })] })] }) }) }));
};


/***/ },

/***/ "./src/features/dictionary/edit/index.ts"
/*!***********************************************!*\
  !*** ./src/features/dictionary/edit/index.ts ***!
  \***********************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   EditRecordModal: () => (/* reexport safe */ _ui_EditRecordModal__WEBPACK_IMPORTED_MODULE_0__.EditRecordModal)
/* harmony export */ });
/* harmony import */ var _ui_EditRecordModal__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./ui/EditRecordModal */ "./src/features/dictionary/edit/ui/EditRecordModal.tsx");
/**
 * Домен «Редактирование записи справочника»: модалка редактирования записи.
 */



/***/ },

/***/ "./src/features/dictionary/edit/ui/EditRecordModal.tsx"
/*!*************************************************************!*\
  !*** ./src/features/dictionary/edit/ui/EditRecordModal.tsx ***!
  \*************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   EditRecordModal: () => (/* binding */ EditRecordModal)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _create_ui_CreateRecordModal__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! ../../create/ui/CreateRecordModal */ "./src/features/dictionary/create/ui/CreateRecordModal.tsx");


const EditRecordModal = (props) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_create_ui_CreateRecordModal__WEBPACK_IMPORTED_MODULE_1__.CreateRecordModal, { ...props, editRecord: props.editRecord }));


/***/ },

/***/ "./src/features/dictionary/index.ts"
/*!******************************************!*\
  !*** ./src/features/dictionary/index.ts ***!
  \******************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   CreateRecordModal: () => (/* reexport safe */ _create__WEBPACK_IMPORTED_MODULE_0__.CreateRecordModal),
/* harmony export */   DeleteRecordDialog: () => (/* reexport safe */ _delete__WEBPACK_IMPORTED_MODULE_2__.DeleteRecordDialog),
/* harmony export */   EditRecordModal: () => (/* reexport safe */ _edit__WEBPACK_IMPORTED_MODULE_1__.EditRecordModal)
/* harmony export */ });
/* harmony import */ var _create__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./create */ "./src/features/dictionary/create/index.ts");
/* harmony import */ var _edit__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! ./edit */ "./src/features/dictionary/edit/index.ts");
/* harmony import */ var _delete__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! ./delete */ "./src/features/dictionary/delete/index.ts");





/***/ },

/***/ "./src/widgets/ddm-dictionaries/config.ts"
/*!************************************************!*\
  !*** ./src/widgets/ddm-dictionaries/config.ts ***!
  \************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DICTIONARIES_SIDEBAR_ITEMS: () => (/* binding */ DICTIONARIES_SIDEBAR_ITEMS)
/* harmony export */ });
/* harmony import */ var _entities_dictionaries_project__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! @entities/dictionaries/project */ "./src/entities/dictionaries/project/index.ts");
/* harmony import */ var _entities_dictionaries_contractor__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @entities/dictionaries/contractor */ "./src/entities/dictionaries/contractor/index.ts");
/* harmony import */ var _entities_dictionaries_contract__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @entities/dictionaries/contract */ "./src/entities/dictionaries/contract/index.ts");
/* harmony import */ var _entities_dictionaries_discipline__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @entities/dictionaries/discipline */ "./src/entities/dictionaries/discipline/index.ts");
/* harmony import */ var _entities_dictionaries_ddm_role__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @entities/dictionaries/ddm-role */ "./src/entities/dictionaries/ddm-role/index.ts");
/* harmony import */ var _entities_dictionaries_matrix_status__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @entities/dictionaries/matrix-status */ "./src/entities/dictionaries/matrix-status/index.ts");
/* harmony import */ var _entities_dictionaries_document_status__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! @entities/dictionaries/document-status */ "./src/entities/dictionaries/document-status/index.ts");
/**
 * Конфиг списка справочников для сайдбара вкладки «Справочники».
 */







const DICTIONARIES_SIDEBAR_ITEMS = [
    { tableName: _entities_dictionaries_project__WEBPACK_IMPORTED_MODULE_0__.REFERENCE_PROJECT_CONFIG.tableName, labelKey: _entities_dictionaries_project__WEBPACK_IMPORTED_MODULE_0__.REFERENCE_PROJECT_CONFIG.labelKey },
    { tableName: _entities_dictionaries_contract__WEBPACK_IMPORTED_MODULE_2__.REFERENCE_CONTRACT_CONFIG.tableName, labelKey: _entities_dictionaries_contract__WEBPACK_IMPORTED_MODULE_2__.REFERENCE_CONTRACT_CONFIG.labelKey },
    { tableName: _entities_dictionaries_contractor__WEBPACK_IMPORTED_MODULE_1__.REFERENCE_CONTRACTOR_CONFIG.tableName, labelKey: _entities_dictionaries_contractor__WEBPACK_IMPORTED_MODULE_1__.REFERENCE_CONTRACTOR_CONFIG.labelKey },
    { tableName: _entities_dictionaries_discipline__WEBPACK_IMPORTED_MODULE_3__.REFERENCE_DISCIPLINE_CONFIG.tableName, labelKey: _entities_dictionaries_discipline__WEBPACK_IMPORTED_MODULE_3__.REFERENCE_DISCIPLINE_CONFIG.labelKey },
    { tableName: _entities_dictionaries_ddm_role__WEBPACK_IMPORTED_MODULE_4__.REFERENCE_DDM_ROLE_CONFIG.tableName, labelKey: _entities_dictionaries_ddm_role__WEBPACK_IMPORTED_MODULE_4__.REFERENCE_DDM_ROLE_CONFIG.labelKey },
    { tableName: _entities_dictionaries_matrix_status__WEBPACK_IMPORTED_MODULE_5__.REFERENCE_MATRIX_STATUS_CONFIG.tableName, labelKey: _entities_dictionaries_matrix_status__WEBPACK_IMPORTED_MODULE_5__.REFERENCE_MATRIX_STATUS_CONFIG.labelKey },
    { tableName: _entities_dictionaries_document_status__WEBPACK_IMPORTED_MODULE_6__.REFERENCE_DOCUMENT_STATUS_CONFIG.tableName, labelKey: _entities_dictionaries_document_status__WEBPACK_IMPORTED_MODULE_6__.REFERENCE_DOCUMENT_STATUS_CONFIG.labelKey },
];


/***/ },

/***/ "./src/widgets/ddm-dictionaries/index.ts"
/*!***********************************************!*\
  !*** ./src/widgets/ddm-dictionaries/index.ts ***!
  \***********************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   Dictionaries: () => (/* reexport safe */ _ui_Dictionaries__WEBPACK_IMPORTED_MODULE_0__.Dictionaries)
/* harmony export */ });
/* harmony import */ var _ui_Dictionaries__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./ui/Dictionaries */ "./src/widgets/ddm-dictionaries/ui/Dictionaries.tsx");



/***/ },

/***/ "./src/widgets/ddm-dictionaries/ui/Dictionaries.tsx"
/*!**********************************************************!*\
  !*** ./src/widgets/ddm-dictionaries/ui/Dictionaries.tsx ***!
  \**********************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   Dictionaries: () => (/* binding */ Dictionaries)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! react */ "./node_modules/react/index.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1___default = /*#__PURE__*/__webpack_require__.n(react__WEBPACK_IMPORTED_MODULE_1__);
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/skeleton/skeleton.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/stack/stack.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/typography/text.mjs");
/* harmony import */ var _dictionary_table__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! ./dictionary-table */ "./src/widgets/ddm-dictionaries/ui/dictionary-table/index.ts");
/* harmony import */ var _DictionariesSidebar__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! ./DictionariesSidebar */ "./src/widgets/ddm-dictionaries/ui/DictionariesSidebar.tsx");
/* harmony import */ var _DictionariesSidebarSkeleton__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! ./DictionariesSidebarSkeleton */ "./src/widgets/ddm-dictionaries/ui/DictionariesSidebarSkeleton.tsx");
/* harmony import */ var _config__WEBPACK_IMPORTED_MODULE_9__ = __webpack_require__(/*! ../config */ "./src/widgets/ddm-dictionaries/config.ts");
/* harmony import */ var _features_dictionary__WEBPACK_IMPORTED_MODULE_10__ = __webpack_require__(/*! @features/dictionary */ "./src/features/dictionary/index.ts");
/* harmony import */ var _entities_dictionaries__WEBPACK_IMPORTED_MODULE_11__ = __webpack_require__(/*! @entities/dictionaries */ "./src/entities/dictionaries/index.ts");
/* harmony import */ var _shared_lib_useDebounce__WEBPACK_IMPORTED_MODULE_12__ = __webpack_require__(/*! @shared/lib/useDebounce */ "./src/shared/lib/useDebounce.ts");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_13__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");
/* harmony import */ var _app_store_appStore__WEBPACK_IMPORTED_MODULE_14__ = __webpack_require__(/*! @app/store/appStore */ "./src/app/store/appStore.ts");

/**
 * Виджет вкладки «Справочники»: сайдбар + таблица + модалки создания/редактирования/удаления.
 */











const Dictionaries = () => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_13__.useT)();
    const locale = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_14__.useAppStore)((s) => s.locale);
    const selectedTableNameStored = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_14__.useAppStore)((s) => s.dictionariesUi.selectedTableName);
    const setSelectedTableNameStored = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_14__.useAppStore)((s) => s.setDictionariesSelectedTableName);
    const [selectedTableName, setSelectedTableName] = (0,react__WEBPACK_IMPORTED_MODULE_1__.useState)(selectedTableNameStored ?? _config__WEBPACK_IMPORTED_MODULE_9__.DICTIONARIES_SIDEBAR_ITEMS[0].tableName);
    const [currentPage, setCurrentPage] = (0,react__WEBPACK_IMPORTED_MODULE_1__.useState)(1);
    const [pageSize, setPageSize] = (0,react__WEBPACK_IMPORTED_MODULE_1__.useState)(10);
    const [selectedRowId, setSelectedRowId] = (0,react__WEBPACK_IMPORTED_MODULE_1__.useState)(null);
    const [filterValues, setFilterValues] = (0,react__WEBPACK_IMPORTED_MODULE_1__.useState)({});
    const debouncedFilterValues = (0,_shared_lib_useDebounce__WEBPACK_IMPORTED_MODULE_12__.useDebounce)(filterValues, 500);
    const [filtersMetadata, setFiltersMetadata] = (0,react__WEBPACK_IMPORTED_MODULE_1__.useState)([]);
    const [createModalOpen, setCreateModalOpen] = (0,react__WEBPACK_IMPORTED_MODULE_1__.useState)(false);
    const [rowToEdit, setRowToEdit] = (0,react__WEBPACK_IMPORTED_MODULE_1__.useState)(null);
    const [rowToDelete, setRowToDelete] = (0,react__WEBPACK_IMPORTED_MODULE_1__.useState)(null);
    const { data: dictionaries, isLoading: dictionariesListLoading } = (0,_entities_dictionaries__WEBPACK_IMPORTED_MODULE_11__.useDictionaries)();
    const selectedDictionary = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => {
        return dictionaries?.find((dict) => dict.TableName === selectedTableName);
    }, [dictionaries, selectedTableName]);
    const selectedDictionaryDisplayName = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => {
        if (!selectedDictionary)
            return t('dictionary');
        const localizedName = locale === 'ru-ru'
            ? selectedDictionary.DisplayName__ru_RU
            : selectedDictionary.DisplayName__en_US;
        return localizedName || selectedDictionary.DisplayName__en_US || t('dictionary');
    }, [selectedDictionary, locale, t]);
    const filtersDataForApi = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => {
        if (Object.keys(debouncedFilterValues).length === 0)
            return [];
        const filterMetaByName = new Map(filtersMetadata
            .filter((f) => !!f?.name)
            .map((f) => [f.name, f]));
        return Object.entries(debouncedFilterValues).reduce((acc, [name, value]) => {
            if (value === null || value === undefined || value === '')
                return acc;
            const isIsCloseFilter = /isclose/i.test(name);
            const meta = filterMetaByName.get(name);
            const xtype = meta?.xtype === 'numberfield' ? 'number' : 'text';
            if (xtype === 'number') {
                const num = typeof value === 'number' ? value : Number(value);
                if (!Number.isFinite(num))
                    return acc;
                if (isIsCloseFilter && num !== 0 && num !== 1)
                    return acc;
                acc.push({ xtype: 'number', name, value: String(num) });
                return acc;
            }
            if (isIsCloseFilter) {
                const num = Number(value);
                if (!Number.isFinite(num) || (num !== 0 && num !== 1))
                    return acc;
                acc.push({ xtype: 'number', name, value: String(num) });
                return acc;
            }
            acc.push({ xtype: 'text', name, value: String(value) });
            return acc;
        }, []);
    }, [debouncedFilterValues, filtersMetadata]);
    const { data, isLoading, error } = (0,_entities_dictionaries__WEBPACK_IMPORTED_MODULE_11__.useDictionaryData)(selectedDictionary?.ID, !!selectedTableName, currentPage, pageSize, filtersDataForApi);
    const permissionResult = (0,_entities_dictionaries__WEBPACK_IMPORTED_MODULE_11__.useDictionaryPermission)(selectedTableName ?? '', data);
    (0,react__WEBPACK_IMPORTED_MODULE_1__.useEffect)(() => {
        if (data?.results?.data?.filtersData) {
            setFiltersMetadata(data.results.data.filtersData);
        }
    }, [data]);
    (0,react__WEBPACK_IMPORTED_MODULE_1__.useEffect)(() => {
        setCurrentPage(1);
    }, [debouncedFilterValues]);
    const handleFilterChange = (name, value) => {
        setFilterValues((prev) => ({ ...prev, [name]: value }));
    };
    const handleFilterReset = () => {
        setFilterValues({});
        setCurrentPage(1);
    };
    const handleRowAction = (action, row) => {
        if (action === 'add' && permissionResult.add)
            setCreateModalOpen(true);
        else if (action === 'edit' && row && permissionResult.modify)
            setRowToEdit(row);
        else if (action === 'delete' && row && permissionResult.del)
            setRowToDelete(row);
    };
    const handleDictionarySelect = (tableName) => {
        setSelectedTableName(tableName);
        setSelectedTableNameStored(tableName);
        setCurrentPage(1);
        setSelectedRowId(null);
        setFilterValues({});
        setFiltersMetadata([]);
    };
    (0,react__WEBPACK_IMPORTED_MODULE_1__.useEffect)(() => {
        if (selectedTableNameStored == null) {
            setSelectedTableNameStored(selectedTableName);
        }
    }, [selectedTableName, selectedTableNameStored, setSelectedTableNameStored]);
    const handleRowSelect = (row) => {
        setSelectedRowId(row == null ? null : row.rownumber ?? row.id);
    };
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Stack, { direction: { base: 'column', md: 'row' }, spacing: 4, height: "100%", align: "flex-start", children: [dictionariesListLoading ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_DictionariesSidebarSkeleton__WEBPACK_IMPORTED_MODULE_8__.DictionariesSidebarSkeleton, {})) : ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_DictionariesSidebar__WEBPACK_IMPORTED_MODULE_7__.DictionariesSidebar, { selectedTableName: selectedTableName, onSelect: handleDictionarySelect })), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Stack, { flex: 1, spacing: 3, minWidth: 0, children: [dictionariesListLoading && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { p: 3, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Stack, { spacing: 3, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Skeleton, { height: "24px", width: "55%", borderRadius: "md" }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Skeleton, { height: "320px", borderRadius: "md" })] }) })), !dictionariesListLoading && selectedDictionary && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { p: 3, borderRadius: "md", overflow: "hidden", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Stack, { spacing: 3, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Text, { fontSize: "md", fontWeight: "semibold", children: selectedDictionaryDisplayName }), error && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { p: 2, borderRadius: "md", bg: "red.50", borderWidth: 1, borderColor: "red.200", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Text, { fontSize: "sm", color: "red.600", fontWeight: "medium", children: [t('messageError'), ": ", error.message] }) })), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_dictionary_table__WEBPACK_IMPORTED_MODULE_6__.DictionaryTable, { data: data, isLoading: isLoading, currentPage: currentPage, pageSize: pageSize, filterValues: filterValues, filtersMetadata: filtersMetadata, onPageChange: setCurrentPage, onPageSizeChange: setPageSize, onFilterChange: handleFilterChange, onFilterReset: handleFilterReset, onRowAction: handleRowAction, permissionResultOverride: permissionResult, selectedRowId: selectedRowId, onRowSelect: handleRowSelect }), selectedDictionary && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_features_dictionary__WEBPACK_IMPORTED_MODULE_10__.CreateRecordModal, { open: createModalOpen || rowToEdit != null, onClose: () => {
                                        setCreateModalOpen(false);
                                        setRowToEdit(null);
                                    }, dictID: selectedDictionary.ID, dictTableName: selectedDictionary.TableName, dictionaryDisplayName: selectedDictionaryDisplayName, editRecord: rowToEdit != null && data?.results?.data?.currentPrimaryKey
                                        ? { row: rowToEdit, pk: data.results.data.currentPrimaryKey }
                                        : null, onSuccess: () => { }, canSubmit: permissionResult.add || permissionResult.modify })), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_features_dictionary__WEBPACK_IMPORTED_MODULE_10__.DeleteRecordDialog, { isOpen: rowToDelete != null, onClose: () => setRowToDelete(null), row: rowToDelete, dictionaryId: selectedDictionary.ID, dictTableName: selectedDictionary.TableName, primaryKey: data?.results?.data?.currentPrimaryKey ?? 'Attr_RecordID', canDelete: permissionResult.del })] }) })), !dictionariesListLoading && !selectedTableName && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { p: 5, textAlign: "center", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Text, { fontSize: "sm", color: "gray.600", children: t('selectDictionary') }) }))] })] }));
};


/***/ },

/***/ "./src/widgets/ddm-dictionaries/ui/DictionariesSidebar.tsx"
/*!*****************************************************************!*\
  !*** ./src/widgets/ddm-dictionaries/ui/DictionariesSidebar.tsx ***!
  \*****************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DictionariesSidebar: () => (/* binding */ DictionariesSidebar)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/flex/flex.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/typography/text.mjs");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");
/* harmony import */ var _config__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! ../config */ "./src/widgets/ddm-dictionaries/config.ts");




const DictionariesSidebar = ({ selectedTableName, onSelect, }) => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_4__.useT)();
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { p: 4, borderRadius: "md", w: "220px", flexShrink: 0, bg: "white", borderWidth: "1px", borderColor: "gray.200", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Flex, { direction: "column", gap: 2, children: _config__WEBPACK_IMPORTED_MODULE_5__.DICTIONARIES_SIDEBAR_ITEMS.map((item) => {
                const isSelected = selectedTableName === item.tableName;
                return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { p: 2, borderRadius: "md", cursor: "pointer", transition: "background-color 0.15s, border-color 0.15s", bg: isSelected ? 'blue.50' : 'gray.50', borderWidth: "1px", borderColor: isSelected ? 'blue.500' : 'gray.200', _hover: !isSelected ? { bg: 'gray.100', borderColor: 'gray.300' } : undefined, onClick: () => onSelect(item.tableName), children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Text, { fontSize: "sm", fontWeight: isSelected ? 600 : 400, color: isSelected ? 'gray.800' : 'gray.500', children: t(item.labelKey) }) }, item.tableName));
            }) }) }));
};


/***/ },

/***/ "./src/widgets/ddm-dictionaries/ui/DictionariesSidebarSkeleton.tsx"
/*!*************************************************************************!*\
  !*** ./src/widgets/ddm-dictionaries/ui/DictionariesSidebarSkeleton.tsx ***!
  \*************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DictionariesSidebarSkeleton: () => (/* binding */ DictionariesSidebarSkeleton)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/flex/flex.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/skeleton/skeleton.mjs");
/* harmony import */ var _config__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! ../config */ "./src/widgets/ddm-dictionaries/config.ts");



function DictionariesSidebarSkeleton() {
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { p: 4, borderRadius: "md", w: "220px", flexShrink: 0, bg: "white", borderWidth: "1px", borderColor: "gray.200", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Flex, { direction: "column", gap: 2, children: _config__WEBPACK_IMPORTED_MODULE_4__.DICTIONARIES_SIDEBAR_ITEMS.map((item) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { p: 2, borderRadius: "md", bg: "gray.50", borderWidth: "1px", borderColor: "gray.200", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Skeleton, { height: "16px", width: "80%", borderRadius: "sm" }) }, item.tableName))) }) }));
}


/***/ },

/***/ "./src/widgets/ddm-dictionaries/ui/dictionary-table/DictionaryPagination/DictionaryPagination.tsx"
/*!********************************************************************************************************!*\
  !*** ./src/widgets/ddm-dictionaries/ui/dictionary-table/DictionaryPagination/DictionaryPagination.tsx ***!
  \********************************************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DictionaryPagination: () => (/* binding */ DictionaryPagination)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! react */ "./node_modules/react/index.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1___default = /*#__PURE__*/__webpack_require__.n(react__WEBPACK_IMPORTED_MODULE_1__);
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/button/button.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/flex/flex.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/typography/text.mjs");
/* harmony import */ var _shared_ui__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! @shared/ui */ "./src/shared/ui/index.ts");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");





/**
 * Компонент пагинации для справочника
 */
const DictionaryPagination = ({ currentPage, totalCount, pageSize, onPageChange, onPageSizeChange, }) => {
    const totalPages = Math.ceil(totalCount / pageSize);
    const startRecord = (currentPage - 1) * pageSize + 1;
    const endRecord = Math.min(currentPage * pageSize, totalCount);
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_7__.useT)();
    const pageSizeSelectOptions = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => [10, 20, 50, 100].map((size) => ({ value: String(size), label: String(size) })), []);
    if (totalPages <= 1) {
        return null;
    }
    const handlePrevious = () => {
        if (currentPage > 1) {
            onPageChange(currentPage - 1);
        }
    };
    const handleNext = () => {
        if (currentPage < totalPages) {
            onPageChange(currentPage + 1);
        }
    };
    const handlePageClick = (page) => {
        if (page >= 1 && page <= totalPages) {
            onPageChange(page);
        }
    };
    const getPageNumbers = () => {
        const pages = [];
        const maxVisible = 5;
        if (totalPages <= maxVisible) {
            for (let i = 1; i <= totalPages; i++) {
                pages.push(i);
            }
        }
        else {
            if (currentPage <= 3) {
                for (let i = 1; i <= 4; i++) {
                    pages.push(i);
                }
                pages.push('...');
                pages.push(totalPages);
            }
            else if (currentPage >= totalPages - 2) {
                pages.push(1);
                pages.push('...');
                for (let i = totalPages - 3; i <= totalPages; i++) {
                    pages.push(i);
                }
            }
            else {
                pages.push(1);
                pages.push('...');
                for (let i = currentPage - 1; i <= currentPage + 1; i++) {
                    pages.push(i);
                }
                pages.push('...');
                pages.push(totalPages);
            }
        }
        return pages;
    };
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { p: 2, borderRadius: "md", bg: "gray.50", borderWidth: "1px", borderColor: "gray.200", fontSize: "sm", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Flex, { justify: "space-between", align: "center", flexWrap: "wrap", gap: 2, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Flex, { gap: 2, align: "center", flexWrap: "wrap", whiteSpace: "nowrap", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Text, { fontSize: "sm", color: "gray.700", fontWeight: "500", children: t('labelShownOf', String(startRecord), String(endRecord), String(totalCount)) }), onPageSizeChange && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Flex, { gap: 1, align: "center", whiteSpace: "nowrap", ml: 2, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Text, { fontSize: "sm", color: "gray.500", children: t('labelOnPage') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_shared_ui__WEBPACK_IMPORTED_MODULE_6__.DropdownSelect, { size: "sm", options: pageSizeSelectOptions, value: String(pageSize), onChange: (value) => {
                                        onPageSizeChange(Number(value));
                                        onPageChange(1);
                                    }, minW: "64px" })] }))] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Flex, { gap: 1, align: "center", flexWrap: "wrap", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Button, { size: "sm", variant: "outline", onClick: handlePrevious, disabled: currentPage === 1, minW: "70px", opacity: currentPage === 1 ? 0.5 : 1, children: t('buttonPrevious') }), getPageNumbers().map((page, index) => {
                            if (page === '...') {
                                return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Text, { fontSize: "sm", color: "gray.500", px: 2, userSelect: "none", children: "..." }, `ellipsis-${index}`));
                            }
                            const pageNum = page;
                            const isActive = pageNum === currentPage;
                            return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Button, { size: "sm", variant: isActive ? 'solid' : 'outline', colorScheme: isActive ? 'blue' : 'gray', onClick: () => handlePageClick(pageNum), minW: "36px", children: pageNum }, pageNum));
                        }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Button, { size: "sm", variant: "outline", onClick: handleNext, disabled: currentPage === totalPages, minW: "70px", opacity: currentPage === totalPages ? 0.5 : 1, children: t('buttonNext') })] })] }) }));
};


/***/ },

/***/ "./src/widgets/ddm-dictionaries/ui/dictionary-table/DictionaryPagination/index.ts"
/*!****************************************************************************************!*\
  !*** ./src/widgets/ddm-dictionaries/ui/dictionary-table/DictionaryPagination/index.ts ***!
  \****************************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DictionaryPagination: () => (/* reexport safe */ _DictionaryPagination__WEBPACK_IMPORTED_MODULE_0__.DictionaryPagination)
/* harmony export */ });
/* harmony import */ var _DictionaryPagination__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./DictionaryPagination */ "./src/widgets/ddm-dictionaries/ui/dictionary-table/DictionaryPagination/DictionaryPagination.tsx");



/***/ },

/***/ "./src/widgets/ddm-dictionaries/ui/dictionary-table/DictionaryTable.tsx"
/*!******************************************************************************!*\
  !*** ./src/widgets/ddm-dictionaries/ui/dictionary-table/DictionaryTable.tsx ***!
  \******************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DictionaryTable: () => (/* binding */ DictionaryTable)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! react */ "./node_modules/react/index.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1___default = /*#__PURE__*/__webpack_require__.n(react__WEBPACK_IMPORTED_MODULE_1__);
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/button/icon-button.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/flex/flex.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/typography/text.mjs");
/* harmony import */ var _chakra_ui_icons__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @chakra-ui/icons */ "./node_modules/@chakra-ui/icons/dist/esm/Add.mjs");
/* harmony import */ var _chakra_ui_icons__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! @chakra-ui/icons */ "./node_modules/@chakra-ui/icons/dist/esm/Delete.mjs");
/* harmony import */ var _chakra_ui_icons__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! @chakra-ui/icons */ "./node_modules/@chakra-ui/icons/dist/esm/Edit.mjs");
/* harmony import */ var _chakra_ui_icons__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! @chakra-ui/icons */ "./node_modules/@chakra-ui/icons/dist/esm/ChevronDown.mjs");
/* harmony import */ var _chakra_ui_icons__WEBPACK_IMPORTED_MODULE_9__ = __webpack_require__(/*! @chakra-ui/icons */ "./node_modules/@chakra-ui/icons/dist/esm/ChevronUp.mjs");
/* harmony import */ var _entities_dictionaries__WEBPACK_IMPORTED_MODULE_10__ = __webpack_require__(/*! @entities/dictionaries */ "./src/entities/dictionaries/index.ts");
/* harmony import */ var _shared_ui__WEBPACK_IMPORTED_MODULE_11__ = __webpack_require__(/*! @shared/ui */ "./src/shared/ui/index.ts");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_12__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");
/* harmony import */ var _DictionaryPagination__WEBPACK_IMPORTED_MODULE_13__ = __webpack_require__(/*! ./DictionaryPagination */ "./src/widgets/ddm-dictionaries/ui/dictionary-table/DictionaryPagination/index.ts");
/* harmony import */ var _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__ = __webpack_require__(/*! ./DictionaryTable.module.css */ "./src/widgets/ddm-dictionaries/ui/dictionary-table/DictionaryTable.module.css");









/**
 * Компонент таблицы для отображения данных справочника
 */
const DictionaryTable = ({ data, isLoading, currentPage = 1, pageSize = 10, filterValues = {}, onPageChange, onPageSizeChange, onFilterChange, onFilterReset, onRowAction, filtersMetadata: externalFiltersMetadata, selectedRowId, onRowSelect, getRowId = (row) => row.rownumber ?? row.id, permissionResultOverride, }) => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_12__.useT)();
    const [sortBy, setSortBy] = (0,react__WEBPACK_IMPORTED_MODULE_1__.useState)(null);
    const [sortDir, setSortDir] = (0,react__WEBPACK_IMPORTED_MODULE_1__.useState)('asc');
    const handleSort = (0,react__WEBPACK_IMPORTED_MODULE_1__.useCallback)((dataIndex) => {
        setSortBy((prev) => {
            if (prev === dataIndex) {
                setSortDir((d) => (d === 'asc' ? 'desc' : 'asc'));
                return prev;
            }
            setSortDir('asc');
            return dataIndex;
        });
    }, []);
    // Мемоизируем видимые колонки: id — первая (по dataIndex или по заголовку "ID"), остальные по order
    const visibleColumns = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => {
        if (!data?.results?.data?.columnData) {
            return [];
        }
        const isIdColumn = (col) => {
            const idx = (col.dataIndex || col.dataIndex_0 || '').toLowerCase();
            const text = (col.text || '').trim().toLowerCase();
            return idx === 'id' || text === 'id';
        };
        const withIndex = data.results.data.columnData
            .filter((col) => !col.hidden)
            .map((col, index) => ({ col, index }));
        return withIndex
            .sort((a, b) => {
            const aId = isIdColumn(a.col);
            const bId = isIdColumn(b.col);
            if (aId && !bId)
                return -1;
            if (!aId && bId)
                return 1;
            const orderA = a.col.order != null ? Number(a.col.order) : 999999;
            const orderB = b.col.order != null ? Number(b.col.order) : 999999;
            if (orderA !== orderB)
                return orderA - orderB;
            return a.index - b.index;
        })
            .map(({ col }) => col);
    }, [data?.results?.data?.columnData]);
    // Извлекаем данные из ответа API
    const { DicrionaryGridData, totalCount, permissions, filtersData, } = data?.results?.data || {};
    // Типизируем filtersData - используем из data или из внешних метаданных, чтобы фильтры не исчезали
    const typedFiltersData = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => {
        // Приоритет 1: filtersData из текущего ответа API
        if (filtersData && filtersData.length > 0) {
            return filtersData;
        }
        // Приоритет 2: внешние метаданные фильтров (сохраненные из предыдущего рендера)
        if (externalFiltersMetadata && externalFiltersMetadata.length > 0) {
            return externalFiltersMetadata;
        }
        // Если нет ни того, ни другого, возвращаем пустой массив
        return [];
    }, [filtersData, externalFiltersMetadata]);
    // Преобразуем permissions из API формата в DictionaryPermissionResult
    const permissionResult = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => {
        if (permissionResultOverride)
            return permissionResultOverride;
        if (!data) {
            return {
                see: false,
                modify: false,
                add: false,
                del: false,
            };
        }
        return (0,_entities_dictionaries__WEBPACK_IMPORTED_MODULE_10__.getDictionaryPermissionsFromData)(data) || {
            see: permissions?.see || false,
            modify: permissions?.modify || false,
            add: permissions?.addDel || false,
            del: permissions?.addDel || false,
        };
    }, [data, permissions, permissionResultOverride]);
    // Определяем, показывать ли скелетон для тела таблицы (только при первой загрузке)
    const isInitialLoading = isLoading && !data;
    // Если нет колонок, но есть метаданные фильтров, все равно показываем структуру
    const hasColumns = visibleColumns.length > 0 || (externalFiltersMetadata && externalFiltersMetadata.length > 0);
    // Функция для получения значения из строки по dataIndex
    const getCellValue = (row, column) => {
        const value = row[column.dataIndex];
        if (value === null || value === undefined || value === '') {
            return '';
        }
        return String(value);
    };
    // Данные для отображения: с учётом сортировки по колонке (клиентская сортировка текущей страницы)
    const displayedRows = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => {
        const rows = DicrionaryGridData ?? [];
        if (!sortBy || rows.length === 0)
            return rows;
        const column = visibleColumns.find((c) => c.dataIndex === sortBy);
        if (!column)
            return rows;
        return [...rows].sort((a, b) => {
            const va = getCellValue(a, column);
            const vb = getCellValue(b, column);
            const na = Number(va);
            const nb = Number(vb);
            const numSort = !Number.isNaN(na) && !Number.isNaN(nb);
            let cmp;
            if (numSort)
                cmp = na - nb;
            else
                cmp = va.localeCompare(vb, undefined, { numeric: true });
            return sortDir === 'asc' ? cmp : -cmp;
        });
    }, [DicrionaryGridData, sortBy, sortDir, visibleColumns]);
    const isRowSelected = (0,react__WEBPACK_IMPORTED_MODULE_1__.useCallback)((row) => selectedRowId != null && getRowId(row) === selectedRowId, [selectedRowId, getRowId]);
    // Колонка действий показывается только если в ячейках будут реальные кнопки (edit/delete).
    const hasActions = !!onRowAction && (permissionResult.modify ||
        permissionResult.del);
    // Если нет колонок и нет метаданных — «Нет данных» только после загрузки (не во время первой загрузки)
    if (!hasColumns && !isInitialLoading) {
        return (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { fontSize: "sm", color: "gray.600", children: t('noData') });
    }
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Flex, { direction: "column", gap: 3, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Flex, { justify: "space-between", align: "center", flexWrap: "wrap", className: _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].bar, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Flex, { gap: 3, align: "center", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { fontSize: "sm", color: "gray.600", children: [t('labelTotal'), ": ", (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { as: "span", fontWeight: 600, children: totalCount || 0 }), ' · ', t('labelShown'), ": ", (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { as: "span", fontWeight: 600, children: DicrionaryGridData?.length || 0 })] }), permissionResult.add && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { fontSize: "xs", color: "gray.600", className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].badge} ${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].badgeSuccess}`, children: t('badgeAdd') })), permissionResult.modify && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { fontSize: "xs", color: "gray.600", className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].badge} ${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].badgeWarning}`, children: t('badgeChange') })), permissionResult.del && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { fontSize: "xs", color: "gray.600", className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].badge} ${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].badgeDanger}`, children: t('badgeDelete') }))] }), (permissionResult.modify || permissionResult.add || permissionResult.del) && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Flex, { gap: 2, align: "center", flexWrap: "wrap", children: onRowAction && (permissionResult.add ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_shared_ui__WEBPACK_IMPORTED_MODULE_11__.PrimaryButton, { size: "sm", onClick: () => onRowAction('add'), leftIcon: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_icons__WEBPACK_IMPORTED_MODULE_5__.AddIcon, { boxSize: 3 }), children: t('buttonAdd') })) : ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("div", { className: _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].barPlaceholder, "aria-hidden": true }))) }))] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_shared_ui__WEBPACK_IMPORTED_MODULE_11__.DataTable, { isLoading: isLoading && !!data, hasFilters: !!(typedFiltersData && typedFiltersData.length > 0), children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)("table", { className: _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].table, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)("thead", { children: [typedFiltersData && typedFiltersData.length > 0 && onFilterChange && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)("tr", { className: _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].headerRow, children: [(() => {
                                            // Используем видимые колонки, если они есть, иначе создаем колонки из фильтров
                                            const columnsForFilters = visibleColumns.length > 0
                                                ? visibleColumns
                                                : typedFiltersData.map((f, i) => ({
                                                    dataIndex: f.name || `filter-${i}`,
                                                    text: f.text || '',
                                                    dataIndex_0: f.name?.split('_').pop() || ''
                                                }));
                                            return columnsForFilters.map((column, index) => {
                                                // Ищем фильтр по dataIndex или dataIndex_0
                                                const filter = typedFiltersData.find((f) => {
                                                    if (!f.name)
                                                        return false;
                                                    const columnDataIndex = column.dataIndex || column.dataIndex_0 || '';
                                                    return f.name === columnDataIndex || f.name.endsWith(columnDataIndex) || f.name.includes(`_${columnDataIndex}`);
                                                });
                                                return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("th", { className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].th} ${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].thFilter} ${index < columnsForFilters.length - 1 ? _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].thFilterRight : ''}`, children: filter && !filter.hidden ? (filter.xtype === 'numberfield' ? ((() => {
                                                        const isIsCloseFilter = /isclose/i.test(filter.name) || /closed/i.test(filter.text || '');
                                                        return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_shared_ui__WEBPACK_IMPORTED_MODULE_11__.DdmInputNumber, { size: "sm", placeholder: filter.emptyText || filter.text, min: isIsCloseFilter ? 0 : undefined, max: isIsCloseFilter ? 1 : undefined, step: isIsCloseFilter ? 1 : undefined, precision: isIsCloseFilter ? 0 : undefined, clampValueOnBlur: isIsCloseFilter ? true : undefined, value: (() => {
                                                                const raw = filterValues[filter.name];
                                                                if (raw === null || raw === undefined || raw === '')
                                                                    return '';
                                                                const num = typeof raw === 'number' ? raw : Number(raw);
                                                                if (!Number.isFinite(num))
                                                                    return '';
                                                                if (isIsCloseFilter) {
                                                                    return num <= 0 ? 0 : 1;
                                                                }
                                                                return num;
                                                            })(), onChange: (e) => {
                                                                if (e.target.value === '') {
                                                                    onFilterChange(filter.name, null);
                                                                    return;
                                                                }
                                                                const num = e.target.valueAsNumber;
                                                                if (!Number.isFinite(num)) {
                                                                    onFilterChange(filter.name, null);
                                                                    return;
                                                                }
                                                                if (isIsCloseFilter) {
                                                                    onFilterChange(filter.name, num <= 0 ? 0 : 1);
                                                                    return;
                                                                }
                                                                onFilterChange(filter.name, num);
                                                            } }));
                                                    })()) : ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_shared_ui__WEBPACK_IMPORTED_MODULE_11__.DdmInput, { size: "sm", placeholder: filter.emptyText || filter.text, value: filterValues[filter.name] === null || filterValues[filter.name] === undefined ? '' : String(filterValues[filter.name] || ''), onChange: (e) => {
                                                            onFilterChange(filter.name, e.target.value === '' ? null : e.target.value);
                                                        } }))) : null }, `filter-${column.dataIndex || index}`));
                                            });
                                        })(), hasActions && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("th", { className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].th} ${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].thFilter} ${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].thActions}`, children: onFilterReset && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_shared_ui__WEBPACK_IMPORTED_MODULE_11__.SecondaryButton, { size: "sm", onClick: onFilterReset, children: t('buttonReset') })) }))] })), visibleColumns.length > 0 && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)("tr", { className: _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].headerRow, children: [visibleColumns.map((column, index) => {
                                            const isSorted = sortBy === column.dataIndex;
                                            return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("th", { className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].th} ${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].thSortable} ${index < visibleColumns.length - 1 ? _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].thFilterRight : ''} ${typedFiltersData && typedFiltersData.length > 0 ? _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].thStickyFilters : ''}`, style: { minWidth: column.width ? `${column.width}px` : '100px' }, onClick: () => handleSort(column.dataIndex), role: "columnheader", "aria-sort": isSorted ? (sortDir === 'asc' ? 'ascending' : 'descending') : undefined, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Flex, { gap: 1, align: "center", className: _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].thSortContent, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { fontSize: "sm", fontWeight: 600, children: column.text }), isSorted && (sortDir === 'asc' ? (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_icons__WEBPACK_IMPORTED_MODULE_9__.ChevronUpIcon, { boxSize: 3.5, className: _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].sortIcon }) : (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_icons__WEBPACK_IMPORTED_MODULE_8__.ChevronDownIcon, { boxSize: 3.5, className: _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].sortIcon }))] }) }, column.dataIndex || index));
                                        }), hasActions && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("th", { className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].th} ${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].thActions} ${typedFiltersData && typedFiltersData.length > 0 ? _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].thStickyFilters : ''}`, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { fontSize: "sm", fontWeight: 600, children: t('labelActions') }) }))] })), visibleColumns.length === 0 && typedFiltersData && typedFiltersData.length > 0 && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)("tr", { className: _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].headerRow, children: [typedFiltersData.map((filter, index) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("th", { className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].th} ${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].thStickyFilters} ${index < typedFiltersData.length - 1 ? _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].thFilterRight : ''}`, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { fontSize: "sm", fontWeight: 600, children: filter.text || filter.name }) }, `header-${filter.name || index}`))), hasActions && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("th", { className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].th} ${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].thActions} ${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].thStickyFilters}`, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { fontSize: "sm", fontWeight: 600, children: t('labelActions') }) }))] }))] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("tbody", { children: isInitialLoading ? (
                            // Показываем скелетон только для тела таблицы при первой загрузке
                            (() => {
                                const columnsCount = visibleColumns.length > 0
                                    ? visibleColumns.length
                                    : (typedFiltersData?.length || 4);
                                const skBar = (colIndex) => colIndex === 0 ? _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].skeletonBarW40 : colIndex === 1 ? _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].skeletonBarW200 : _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].skeletonBarW120;
                                return Array.from({ length: pageSize }).map((_, rowIndex) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)("tr", { className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].row} ${rowIndex % 2 === 0 ? _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].rowEven : _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].rowOdd}`, children: [Array.from({ length: columnsCount }).map((_, colIndex) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("td", { className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].cell} ${colIndex < columnsCount - 1 ? _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].cellBorderRight : ''}`, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("div", { className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].skeletonBar} ${skBar(colIndex)}` }) }, `skeleton-${rowIndex}-${colIndex}`))), hasActions && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("td", { className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].cell} ${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].cellActions}`, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("div", { className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].skeletonBar} ${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].skeletonBarAction}` }) }))] }, `skeleton-${rowIndex}`)));
                            })()) : !displayedRows.length ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("tr", { children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("td", { colSpan: visibleColumns.length + (hasActions ? 1 : 0), className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].cell} ${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].cellEmpty}`, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { fontSize: "sm", color: "gray.600", children: t('noData') }) }) })) : (displayedRows.map((row, rowIndex) => {
                                const selected = onRowSelect && isRowSelected(row);
                                return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)("tr", { className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].row} ${rowIndex % 2 === 0 ? _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].rowEven : _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].rowOdd} ${selected ? _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].rowSelected : ''}`, onClick: onRowSelect ? (e) => { if (!e.target.closest('button'))
                                        onRowSelect(row); } : undefined, role: onRowSelect ? 'button' : undefined, tabIndex: onRowSelect ? 0 : undefined, onKeyDown: onRowSelect ? (e) => { if (e.key === 'Enter' || e.key === ' ') {
                                        e.preventDefault();
                                        onRowSelect(row);
                                    } } : undefined, children: [visibleColumns.map((column, colIndex) => {
                                            const value = getCellValue(row, column);
                                            const isIdCol = (column.dataIndex || column.dataIndex_0 || '').toLowerCase() === 'id' ||
                                                (column.text || '').trim().toLowerCase() === 'id';
                                            return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("td", { className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].cell} ${isIdCol ? _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].cellNoWrap : ''} ${colIndex < visibleColumns.length - 1 ? _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].cellBorderRight : ''}`, title: value || undefined, children: value ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { fontSize: "md", children: value })) : ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { fontSize: "md", color: "gray.500", className: _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].cellItalic, children: "\u2014" })) }, column.dataIndex || colIndex));
                                        }), hasActions && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("td", { className: `${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].cell} ${_DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].cellActions}`, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Flex, { gap: 2, justify: "center", align: "center", className: _DictionaryTable_module_css__WEBPACK_IMPORTED_MODULE_14__["default"].actionsWrap, children: [permissionResult.modify && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.IconButton, { size: "sm", variant: "ghost", icon: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_icons__WEBPACK_IMPORTED_MODULE_7__.EditIcon, { boxSize: 3.5 }), "aria-label": t('buttonEdit'), onClick: () => onRowAction?.('edit', row) })), permissionResult.del && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.IconButton, { size: "sm", variant: "ghost", icon: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_icons__WEBPACK_IMPORTED_MODULE_6__.DeleteIcon, { boxSize: 3.5 }), "aria-label": t('buttonDelete'), onClick: () => onRowAction?.('delete', row) }))] }) }))] }, row.rownumber ?? rowIndex));
                            })) })] }) }), onPageChange && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_DictionaryPagination__WEBPACK_IMPORTED_MODULE_13__.DictionaryPagination, { currentPage: currentPage, totalCount: totalCount || 0, pageSize: pageSize, onPageChange: onPageChange, onPageSizeChange: onPageSizeChange }))] }));
};


/***/ },

/***/ "./src/widgets/ddm-dictionaries/ui/dictionary-table/index.ts"
/*!*******************************************************************!*\
  !*** ./src/widgets/ddm-dictionaries/ui/dictionary-table/index.ts ***!
  \*******************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DictionaryPagination: () => (/* reexport safe */ _DictionaryPagination__WEBPACK_IMPORTED_MODULE_1__.DictionaryPagination),
/* harmony export */   DictionaryTable: () => (/* reexport safe */ _DictionaryTable__WEBPACK_IMPORTED_MODULE_0__.DictionaryTable)
/* harmony export */ });
/* harmony import */ var _DictionaryTable__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./DictionaryTable */ "./src/widgets/ddm-dictionaries/ui/dictionary-table/DictionaryTable.tsx");
/* harmony import */ var _DictionaryPagination__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! ./DictionaryPagination */ "./src/widgets/ddm-dictionaries/ui/dictionary-table/DictionaryPagination/index.ts");




/***/ },

/***/ "./node_modules/@chakra-ui/react/dist/esm/checkbox/checkbox-context.mjs"
/*!******************************************************************************!*\
  !*** ./node_modules/@chakra-ui/react/dist/esm/checkbox/checkbox-context.mjs ***!
  \******************************************************************************/
(__unused_webpack___webpack_module__, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   CheckboxGroupProvider: () => (/* binding */ CheckboxGroupProvider),
/* harmony export */   useCheckboxGroupContext: () => (/* binding */ useCheckboxGroupContext)
/* harmony export */ });
/* harmony import */ var _chakra_ui_utils_context__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! @chakra-ui/utils/context */ "./node_modules/@chakra-ui/utils/dist/esm/context.mjs");
'use client';


const [CheckboxGroupProvider, useCheckboxGroupContext] = (0,_chakra_ui_utils_context__WEBPACK_IMPORTED_MODULE_0__.createContext)({
  name: "CheckboxGroupContext",
  strict: false
});




/***/ },

/***/ "./node_modules/@chakra-ui/react/dist/esm/checkbox/checkbox-icon.mjs"
/*!***************************************************************************!*\
  !*** ./node_modules/@chakra-ui/react/dist/esm/checkbox/checkbox-icon.mjs ***!
  \***************************************************************************/
(__unused_webpack___webpack_module__, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   CheckboxIcon: () => (/* binding */ CheckboxIcon)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _system_factory_mjs__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! ../system/factory.mjs */ "./node_modules/@chakra-ui/react/dist/esm/system/factory.mjs");
'use client';



function CheckIcon(props) {
  return /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(
    _system_factory_mjs__WEBPACK_IMPORTED_MODULE_1__.chakra.svg,
    {
      width: "1.2em",
      viewBox: "0 0 12 10",
      style: {
        fill: "none",
        strokeWidth: 2,
        stroke: "currentColor",
        strokeDasharray: 16
      },
      ...props,
      children: /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("polyline", { points: "1.5 6 4.5 9 10.5 1" })
    }
  );
}
function IndeterminateIcon(props) {
  return /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(
    _system_factory_mjs__WEBPACK_IMPORTED_MODULE_1__.chakra.svg,
    {
      width: "1.2em",
      viewBox: "0 0 24 24",
      style: { stroke: "currentColor", strokeWidth: 4 },
      ...props,
      children: /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("line", { x1: "21", x2: "3", y1: "12", y2: "12" })
    }
  );
}
function CheckboxIcon(props) {
  const { isIndeterminate, isChecked, ...rest } = props;
  const BaseIcon = isIndeterminate ? IndeterminateIcon : CheckIcon;
  return isChecked || isIndeterminate ? /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(
    _system_factory_mjs__WEBPACK_IMPORTED_MODULE_1__.chakra.div,
    {
      style: {
        display: "flex",
        alignItems: "center",
        justifyContent: "center",
        height: "100%"
      },
      children: /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(BaseIcon, { ...rest })
    }
  ) : null;
}




/***/ },

/***/ "./node_modules/@chakra-ui/react/dist/esm/checkbox/checkbox.mjs"
/*!**********************************************************************!*\
  !*** ./node_modules/@chakra-ui/react/dist/esm/checkbox/checkbox.mjs ***!
  \**********************************************************************/
(__unused_webpack___webpack_module__, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   Checkbox: () => (/* binding */ Checkbox)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_styled_system__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/styled-system */ "./node_modules/@chakra-ui/styled-system/dist/esm/theming-props.mjs");
/* harmony import */ var _chakra_ui_utils__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/utils */ "./node_modules/@chakra-ui/utils/dist/esm/call-all.mjs");
/* harmony import */ var _chakra_ui_utils__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/utils */ "./node_modules/@chakra-ui/utils/dist/esm/compact.mjs");
/* harmony import */ var _chakra_ui_utils__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/utils */ "./node_modules/@chakra-ui/utils/dist/esm/cx.mjs");
/* harmony import */ var _emotion_react__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @emotion/react */ "./node_modules/@emotion/react/dist/emotion-react.browser.development.esm.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! react */ "./node_modules/react/index.js");
/* harmony import */ var _checkbox_context_mjs__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! ./checkbox-context.mjs */ "./node_modules/@chakra-ui/react/dist/esm/checkbox/checkbox-context.mjs");
/* harmony import */ var _checkbox_icon_mjs__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! ./checkbox-icon.mjs */ "./node_modules/@chakra-ui/react/dist/esm/checkbox/checkbox-icon.mjs");
/* harmony import */ var _use_checkbox_mjs__WEBPACK_IMPORTED_MODULE_9__ = __webpack_require__(/*! ./use-checkbox.mjs */ "./node_modules/@chakra-ui/react/dist/esm/checkbox/use-checkbox.mjs");
/* harmony import */ var _use_initial_animation_state_mjs__WEBPACK_IMPORTED_MODULE_10__ = __webpack_require__(/*! ./use-initial-animation-state.mjs */ "./node_modules/@chakra-ui/react/dist/esm/checkbox/use-initial-animation-state.mjs");
/* harmony import */ var _system_forward_ref_mjs__WEBPACK_IMPORTED_MODULE_11__ = __webpack_require__(/*! ../system/forward-ref.mjs */ "./node_modules/@chakra-ui/react/dist/esm/system/forward-ref.mjs");
/* harmony import */ var _system_use_style_config_mjs__WEBPACK_IMPORTED_MODULE_12__ = __webpack_require__(/*! ../system/use-style-config.mjs */ "./node_modules/@chakra-ui/react/dist/esm/system/use-style-config.mjs");
/* harmony import */ var _system_factory_mjs__WEBPACK_IMPORTED_MODULE_13__ = __webpack_require__(/*! ../system/factory.mjs */ "./node_modules/@chakra-ui/react/dist/esm/system/factory.mjs");
'use client';













const controlStyles = {
  display: "inline-flex",
  alignItems: "center",
  justifyContent: "center",
  verticalAlign: "top",
  userSelect: "none",
  flexShrink: 0
};
const rootStyles = {
  cursor: "pointer",
  display: "inline-flex",
  alignItems: "center",
  verticalAlign: "top",
  position: "relative"
};
const checkAnim = (0,_emotion_react__WEBPACK_IMPORTED_MODULE_5__.keyframes)({
  from: {
    opacity: 0,
    strokeDashoffset: 16,
    transform: "scale(0.95)"
  },
  to: {
    opacity: 1,
    strokeDashoffset: 0,
    transform: "scale(1)"
  }
});
const indeterminateOpacityAnim = (0,_emotion_react__WEBPACK_IMPORTED_MODULE_5__.keyframes)({
  from: {
    opacity: 0
  },
  to: {
    opacity: 1
  }
});
const indeterminateScaleAnim = (0,_emotion_react__WEBPACK_IMPORTED_MODULE_5__.keyframes)({
  from: {
    transform: "scaleX(0.65)"
  },
  to: {
    transform: "scaleX(1)"
  }
});
const Checkbox = (0,_system_forward_ref_mjs__WEBPACK_IMPORTED_MODULE_11__.forwardRef)(
  function Checkbox2(props, ref) {
    const group = (0,_checkbox_context_mjs__WEBPACK_IMPORTED_MODULE_7__.useCheckboxGroupContext)();
    const mergedProps = { ...group, ...props };
    const styles = (0,_system_use_style_config_mjs__WEBPACK_IMPORTED_MODULE_12__.useMultiStyleConfig)("Checkbox", mergedProps);
    const ownProps = (0,_chakra_ui_styled_system__WEBPACK_IMPORTED_MODULE_1__.omitThemingProps)(props);
    const {
      spacing = "0.5rem",
      className,
      children,
      iconColor,
      iconSize,
      icon = /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_checkbox_icon_mjs__WEBPACK_IMPORTED_MODULE_8__.CheckboxIcon, {}),
      isChecked: isCheckedProp,
      isDisabled = group?.isDisabled,
      onChange: onChangeProp,
      inputProps,
      ...rest
    } = ownProps;
    let isChecked = isCheckedProp;
    if (group?.value && ownProps.value) {
      isChecked = group.value.includes(ownProps.value);
    }
    let onChange = onChangeProp;
    if (group?.onChange && ownProps.value) {
      onChange = (0,_chakra_ui_utils__WEBPACK_IMPORTED_MODULE_2__.callAll)(group.onChange, onChangeProp);
    }
    const {
      state,
      getInputProps,
      getCheckboxProps,
      getLabelProps,
      getRootProps
    } = (0,_use_checkbox_mjs__WEBPACK_IMPORTED_MODULE_9__.useCheckbox)({
      ...rest,
      isDisabled,
      isChecked,
      onChange
    });
    const shouldAnimate = (0,_use_initial_animation_state_mjs__WEBPACK_IMPORTED_MODULE_10__.useInitialAnimationState)(state.isChecked);
    const iconStyles = (0,react__WEBPACK_IMPORTED_MODULE_6__.useMemo)(
      () => ({
        animation: !shouldAnimate ? void 0 : state.isIndeterminate ? `${indeterminateOpacityAnim} 20ms linear, ${indeterminateScaleAnim} 200ms linear` : `${checkAnim} 200ms linear`,
        ...styles.icon,
        ...(0,_chakra_ui_utils__WEBPACK_IMPORTED_MODULE_3__.compact)({
          fontSize: iconSize,
          color: iconColor
        })
      }),
      [iconColor, iconSize, shouldAnimate, state.isIndeterminate, styles.icon]
    );
    const clonedIcon = (0,react__WEBPACK_IMPORTED_MODULE_6__.cloneElement)(icon, {
      __css: iconStyles,
      isIndeterminate: state.isIndeterminate,
      isChecked: state.isChecked
    });
    return /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(
      _system_factory_mjs__WEBPACK_IMPORTED_MODULE_13__.chakra.label,
      {
        __css: { ...rootStyles, ...styles.container },
        className: (0,_chakra_ui_utils__WEBPACK_IMPORTED_MODULE_4__.cx)("chakra-checkbox", className),
        ...getRootProps(),
        children: [
          /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(
            "input",
            {
              className: "chakra-checkbox__input",
              ...getInputProps(inputProps, ref)
            }
          ),
          /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(
            _system_factory_mjs__WEBPACK_IMPORTED_MODULE_13__.chakra.span,
            {
              __css: { ...controlStyles, ...styles.control },
              className: "chakra-checkbox__control",
              ...getCheckboxProps(),
              children: clonedIcon
            }
          ),
          children && /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(
            _system_factory_mjs__WEBPACK_IMPORTED_MODULE_13__.chakra.span,
            {
              className: "chakra-checkbox__label",
              ...getLabelProps(),
              __css: {
                marginStart: spacing,
                ...styles.label
              },
              children
            }
          )
        ]
      }
    );
  }
);
Checkbox.displayName = "Checkbox";




/***/ },

/***/ "./node_modules/@chakra-ui/react/dist/esm/checkbox/use-initial-animation-state.mjs"
/*!*****************************************************************************************!*\
  !*** ./node_modules/@chakra-ui/react/dist/esm/checkbox/use-initial-animation-state.mjs ***!
  \*****************************************************************************************/
(__unused_webpack___webpack_module__, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   useInitialAnimationState: () => (/* binding */ useInitialAnimationState)
/* harmony export */ });
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react */ "./node_modules/react/index.js");
'use client';


function useInitialAnimationState(isChecked) {
  const [previousIsChecked, setPreviousIsChecked] = (0,react__WEBPACK_IMPORTED_MODULE_0__.useState)(isChecked);
  const [shouldAnimate, setShouldAnimate] = (0,react__WEBPACK_IMPORTED_MODULE_0__.useState)(false);
  if (isChecked !== previousIsChecked) {
    setShouldAnimate(true);
    setPreviousIsChecked(isChecked);
  }
  return shouldAnimate;
}




/***/ },

/***/ "./node_modules/@chakra-ui/react/dist/esm/divider/divider.mjs"
/*!********************************************************************!*\
  !*** ./node_modules/@chakra-ui/react/dist/esm/divider/divider.mjs ***!
  \********************************************************************/
(__unused_webpack___webpack_module__, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   Divider: () => (/* binding */ Divider)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_styled_system__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/styled-system */ "./node_modules/@chakra-ui/styled-system/dist/esm/theming-props.mjs");
/* harmony import */ var _chakra_ui_utils__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/utils */ "./node_modules/@chakra-ui/utils/dist/esm/cx.mjs");
/* harmony import */ var _system_forward_ref_mjs__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! ../system/forward-ref.mjs */ "./node_modules/@chakra-ui/react/dist/esm/system/forward-ref.mjs");
/* harmony import */ var _system_use_style_config_mjs__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! ../system/use-style-config.mjs */ "./node_modules/@chakra-ui/react/dist/esm/system/use-style-config.mjs");
/* harmony import */ var _system_factory_mjs__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! ../system/factory.mjs */ "./node_modules/@chakra-ui/react/dist/esm/system/factory.mjs");
'use client';







const Divider = (0,_system_forward_ref_mjs__WEBPACK_IMPORTED_MODULE_3__.forwardRef)(
  function Divider2(props, ref) {
    const {
      borderLeftWidth,
      borderBottomWidth,
      borderTopWidth,
      borderRightWidth,
      borderWidth,
      borderStyle,
      borderColor,
      ...styles
    } = (0,_system_use_style_config_mjs__WEBPACK_IMPORTED_MODULE_4__.useStyleConfig)("Divider", props);
    const {
      className,
      orientation = "horizontal",
      __css,
      ...rest
    } = (0,_chakra_ui_styled_system__WEBPACK_IMPORTED_MODULE_1__.omitThemingProps)(props);
    const dividerStyles = {
      vertical: {
        borderLeftWidth: borderLeftWidth || borderRightWidth || borderWidth || "1px",
        height: "100%"
      },
      horizontal: {
        borderBottomWidth: borderBottomWidth || borderTopWidth || borderWidth || "1px",
        width: "100%"
      }
    };
    return /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(
      _system_factory_mjs__WEBPACK_IMPORTED_MODULE_5__.chakra.hr,
      {
        ref,
        "aria-orientation": orientation,
        ...rest,
        __css: {
          ...styles,
          border: "0",
          borderColor,
          borderStyle,
          ...dividerStyles[orientation],
          ...__css
        },
        className: (0,_chakra_ui_utils__WEBPACK_IMPORTED_MODULE_2__.cx)("chakra-divider", className)
      }
    );
  }
);
Divider.displayName = "Divider";




/***/ }

}]);
//# sourceMappingURL=ddm-dictionaries.js.map