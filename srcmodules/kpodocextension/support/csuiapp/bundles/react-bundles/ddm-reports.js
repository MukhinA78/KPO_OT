"use strict";
(Object(typeof self !== 'undefined' ? self : this)["webpackChunkkpodocextension_bundles_react_app"] = Object(typeof self !== 'undefined' ? self : this)["webpackChunkkpodocextension_bundles_react_app"] || []).push([["ddm-reports"],{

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

/***/ "./src/entities/report/api/current-ddms-api.ts"
/*!*****************************************************!*\
  !*** ./src/entities/report/api/current-ddms-api.ts ***!
  \*****************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   buildCurrentDdmsParams: () => (/* binding */ buildCurrentDdmsParams),
/* harmony export */   getCurrentDdms: () => (/* binding */ getCurrentDdms)
/* harmony export */ });
/* harmony import */ var _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! @shared/config/endpoints */ "./src/shared/config/endpoints.ts");
/**
 * API Widget 1: список текущих DDMs (GET GetCurrentDDMs).
 * Маппинг полей из ответа бэка в формат фронта.
 */

function pickString(obj, ...keys) {
    for (const k of keys) {
        const v = obj[k];
        if (v === undefined || v === null)
            continue;
        const s = String(v);
        if (!s)
            continue;
        return s;
    }
    return undefined;
}
function pickNumber(obj, ...keys) {
    for (const k of keys) {
        const v = obj[k];
        if (v === undefined || v === null || v === '')
            continue;
        const n = Number(v);
        if (!Number.isNaN(n))
            return n;
    }
    return undefined;
}
function mapCurrentDdmBackendItem(item) {
    return {
        projectId: pickNumber(item, 'projectid', 'projectId', 'ProjectID'),
        projectName: pickString(item, 'projectname', 'projectName', 'ProjectName') ?? '',
        contractorId: pickNumber(item, 'contractorid', 'contractorId', 'ContractorID'),
        contractor: pickString(item, 'contractor', 'contractorname', 'contractorName', 'ContractorName') ?? '',
        contractId: pickNumber(item, 'contractid', 'contractId', 'ContractID'),
        contractNumber: pickString(item, 'contractnumber', 'contractNumber', 'ContractCode', 'contractcode'),
        ddmId: pickNumber(item, 'ddmid', 'ddmId', 'DDMID'),
        ddmStartDate: pickString(item, 'ddmstartdate', 'ddmStartDate', 'DDMStartDate') ?? '',
        plannedCompletionDate: pickString(item, 'plannedcompletiondate', 'plannedCompletionDate', 'PlannedCompletionDate') ?? '',
        daysRemainingOrOverdue: pickNumber(item, 'daysremainingoroverdue', 'daysRemainingOrOverdue', 'DaysRemainingOrOverdue') ?? 0,
        currentStatus: pickString(item, 'currentstatus', 'currentStatus', 'CurrentStatus') ?? '',
        completionByDisciplinePercent: pickNumber(item, 'completionbydisciplinepercent', 'completionByDisciplinePercent', 'CompletionByDisciplinePercent') ??
            0,
    };
}
/** GetCurrentDDMs: бэк обрабатывает только pagination; filters — пустой объект (единый контракт query). */
function buildCurrentDdmsParams(pagination) {
    return {
        filters: '{}',
        pagination: JSON.stringify({ pageNumber: pagination.pageNumber, pageSize: pagination.pageSize }),
    };
}
async function getCurrentDdms(apiClient, pagination) {
    const ep = _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINTS[_shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.REPORTS_CURRENT_DDMS];
    const params = buildCurrentDdmsParams(pagination);
    const raw = await apiClient.get(ep.path, params);
    const rawRows = raw?.results?.data ?? [];
    const totalCount = raw?.results?.totalCount ?? rawRows.length;
    return {
        rows: rawRows.map((r) => mapCurrentDdmBackendItem(r)),
        totalCount,
    };
}


/***/ },

/***/ "./src/entities/report/api/discipline-completion-api.ts"
/*!**************************************************************!*\
  !*** ./src/entities/report/api/discipline-completion-api.ts ***!
  \**************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   buildDisciplineCompletionParams: () => (/* binding */ buildDisciplineCompletionParams),
/* harmony export */   getDisciplineCompletionChart: () => (/* binding */ getDisciplineCompletionChart)
/* harmony export */ });
/* harmony import */ var _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! @shared/config/endpoints */ "./src/shared/config/endpoints.ts");

function buildDisciplineCompletionParams(filters, pagination) {
    const apiFilters = {};
    if (filters.ddmId != null && !Number.isNaN(filters.ddmId))
        apiFilters.DDMID = filters.ddmId;
    return {
        filters: JSON.stringify(apiFilters),
        pagination: JSON.stringify({
            pageNumber: pagination.pageNumber,
            pageSize: pagination.pageSize,
        }),
    };
}
function mapDisciplineCompletionItem(item) {
    return {
        disciplineId: Number(item.disciplineid ?? 0),
        disciplineName: String(item.disciplinename ?? ''),
        percentCompleted: Number(item.completionpercent ?? 0),
        isZero: Number(item.iszerocompletion ?? 0) === 1,
        isOverdue: Number(item.hasoverdue ?? 0) === 1,
    };
}
async function getDisciplineCompletionChart(apiClient, filters = {}, pagination) {
    const ep = _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINTS[_shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DISCIPLINE_COMPLETION_CHART];
    const response = await apiClient.get(ep.path, buildDisciplineCompletionParams(filters, pagination));
    const rawRows = response?.results?.data ?? [];
    return {
        rows: rawRows.map(mapDisciplineCompletionItem),
        totalCount: response?.results?.totalCount ?? rawRows.length,
    };
}


/***/ },

/***/ "./src/entities/report/api/due-soon-ddms.api.ts"
/*!******************************************************!*\
  !*** ./src/entities/report/api/due-soon-ddms.api.ts ***!
  \******************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   buildDueSoonDdmsParams: () => (/* binding */ buildDueSoonDdmsParams),
/* harmony export */   getDueSoonDDMs: () => (/* binding */ getDueSoonDDMs)
/* harmony export */ });
/* harmony import */ var _shared_config__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! @shared/config */ "./src/shared/config/index.ts");

function buildDueSoonDdmsParams(filters, pagination) {
    return {
        filters: JSON.stringify(filters),
        pagination: JSON.stringify(pagination),
    };
}
async function getDueSoonDDMs(apiClient, filters, pagination) {
    const ep = _shared_config__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINTS[_shared_config__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DUE_SOON_DDMS];
    const params = buildDueSoonDdmsParams(filters, pagination);
    const response = await apiClient.get(ep.path, params);
    const rawRows = response?.results?.data ?? [];
    const totalCount = response?.results?.totalCount ?? rawRows.length;
    return {
        rows: rawRows.map((r) => mapDueSoonDdmBackendItem(r)),
        totalCount,
    };
}
function mapDueSoonDdmBackendItem(item) {
    return {
        ddmId: item.ddmid,
        projectName: item.projectname,
        dueDate: item.duedate,
        daysLeft: item.daysremainingoverdue,
        overdue: item.daysremainingoverdue < 0,
        taskLink: item?.tasklink,
    };
}


/***/ },

/***/ "./src/entities/report/api/excel-export.ts"
/*!*************************************************!*\
  !*** ./src/entities/report/api/excel-export.ts ***!
  \*************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   buildExcelOutputQuery: () => (/* binding */ buildExcelOutputQuery),
/* harmony export */   downloadExcelFromApiResponse: () => (/* binding */ downloadExcelFromApiResponse)
/* harmony export */ });
/**
 * Общие query-параметры и скачивание для Excel-экспорта отчётов (GET + output).
 */
const DEFAULT_XLSX_TYPE = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
function buildExcelOutputQuery(output) {
    return {
        output: JSON.stringify({
            format: 'excelBase64',
            ...(output?.fileName ? { fileName: output.fileName } : {}),
            ...(output?.sheetName ? { sheetName: output.sheetName } : {}),
        }),
    };
}
function downloadBase64AsFile(base64, filename, contentType) {
    const binary = atob(base64);
    const bytes = new Uint8Array(binary.length);
    for (let i = 0; i < binary.length; i++) {
        bytes[i] = binary.charCodeAt(i);
    }
    const blob = new Blob([bytes], { type: contentType });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = filename;
    a.click();
    URL.revokeObjectURL(url);
}
function downloadExcelFromApiResponse(response, fallbackFileName) {
    const contentType = response?.results?.contentType || DEFAULT_XLSX_TYPE;
    const fileName = response?.results?.fileName || fallbackFileName;
    const base64 = response?.results?.data;
    if (!base64) {
        return { ok: false, message: 'Export response missing data' };
    }
    downloadBase64AsFile(base64, fileName, contentType);
    return { ok: true };
}


/***/ },

/***/ "./src/entities/report/api/hooks.ts"
/*!******************************************!*\
  !*** ./src/entities/report/api/hooks.ts ***!
  \******************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   useCurrentDdms: () => (/* binding */ useCurrentDdms),
/* harmony export */   useDisciplineCompletion: () => (/* binding */ useDisciplineCompletion),
/* harmony export */   useDueSoonDDMs: () => (/* binding */ useDueSoonDDMs),
/* harmony export */   useExportReportsMutation: () => (/* binding */ useExportReportsMutation),
/* harmony export */   useReportsDashboard: () => (/* binding */ useReportsDashboard),
/* harmony export */   useWorkloadByDiscipline: () => (/* binding */ useWorkloadByDiscipline)
/* harmony export */ });
/* harmony import */ var _tanstack_react_query__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! @tanstack/react-query */ "./node_modules/@tanstack/react-query/build/modern/useQuery.js");
/* harmony import */ var _tanstack_react_query__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @tanstack/react-query */ "./node_modules/@tanstack/react-query/build/modern/QueryClientProvider.js");
/* harmony import */ var _tanstack_react_query__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @tanstack/react-query */ "./node_modules/@tanstack/query-core/build/modern/utils.js");
/* harmony import */ var _tanstack_react_query__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @tanstack/react-query */ "./node_modules/@tanstack/react-query/build/modern/useMutation.js");
/* harmony import */ var _shared_api_query_client__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @shared/api/query-client */ "./src/shared/api/query-client.tsx");
/* harmony import */ var _report_excel_api__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! ./report-excel-api */ "./src/entities/report/api/report-excel-api.ts");
/* harmony import */ var _current_ddms_api__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! ./current-ddms-api */ "./src/entities/report/api/current-ddms-api.ts");
/* harmony import */ var _due_soon_ddms_api__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! ./due-soon-ddms.api */ "./src/entities/report/api/due-soon-ddms.api.ts");
/* harmony import */ var _workload_by_discipline_api__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! ./workload-by-discipline-api */ "./src/entities/report/api/workload-by-discipline-api.ts");
/* harmony import */ var _reports_api__WEBPACK_IMPORTED_MODULE_9__ = __webpack_require__(/*! ./reports-api */ "./src/entities/report/api/reports-api.ts");
/* harmony import */ var _discipline_completion_api__WEBPACK_IMPORTED_MODULE_10__ = __webpack_require__(/*! ./discipline-completion-api */ "./src/entities/report/api/discipline-completion-api.ts");
/**
 * Хуки для отчётов: дашборд и экспорт. Раздел 4 ФД.
 */








const reportKeys = {
    all: ['report'],
    dashboard: (filters) => [...reportKeys.all, 'dashboard', JSON.stringify(filters)],
    currentDdms: (pageNumber, pageSize) => [...reportKeys.all, 'currentDdms', pageNumber, pageSize],
    dueSoonDDMs: (filters, pageNumber, pageSize) => [...reportKeys.all, 'dueSoonDDMs', JSON.stringify(filters), pageNumber, pageSize],
    workloadByDiscipline: (filters, pageNumber, pageSize) => [...reportKeys.all, 'workloadByDiscipline', JSON.stringify(filters), pageNumber, pageSize],
    disciplineCompletion: (filters, pageNumber, pageSize) => [...reportKeys.all, 'disciplineCompletion', JSON.stringify(filters), pageNumber, pageSize],
};
function useCurrentDdms(pageNumber, pageSize) {
    const apiClient = (0,_shared_api_query_client__WEBPACK_IMPORTED_MODULE_4__.useApiClient)();
    return (0,_tanstack_react_query__WEBPACK_IMPORTED_MODULE_0__.useQuery)({
        queryKey: reportKeys.currentDdms(pageNumber, pageSize),
        queryFn: () => (0,_current_ddms_api__WEBPACK_IMPORTED_MODULE_6__.getCurrentDdms)(apiClient, { pageNumber, pageSize }),
        staleTime: 30 * 1000,
        placeholderData: _tanstack_react_query__WEBPACK_IMPORTED_MODULE_2__.keepPreviousData,
    });
}
function useReportsDashboard(filters = {}) {
    const apiClient = (0,_shared_api_query_client__WEBPACK_IMPORTED_MODULE_4__.useApiClient)();
    return (0,_tanstack_react_query__WEBPACK_IMPORTED_MODULE_0__.useQuery)({
        queryKey: reportKeys.dashboard(filters),
        queryFn: () => (0,_reports_api__WEBPACK_IMPORTED_MODULE_9__.getReportsDashboard)(apiClient, filters),
        staleTime: 30 * 1000,
    });
}
function useExportReportsMutation() {
    const apiClient = (0,_shared_api_query_client__WEBPACK_IMPORTED_MODULE_4__.useApiClient)();
    const queryClient = (0,_tanstack_react_query__WEBPACK_IMPORTED_MODULE_1__.useQueryClient)();
    return (0,_tanstack_react_query__WEBPACK_IMPORTED_MODULE_3__.useMutation)({
        mutationFn: async (payload) => {
            const { output } = payload;
            switch (payload.tab) {
                case 'current-ddms':
                    return (0,_report_excel_api__WEBPACK_IMPORTED_MODULE_5__.exportCurrentDdmsExcel)(apiClient, payload.pagination, output);
                case 'due-soon':
                    return (0,_report_excel_api__WEBPACK_IMPORTED_MODULE_5__.exportDueSoonDdmsExcel)(apiClient, payload.dueSoon, payload.pagination, output);
                case 'workload':
                    return (0,_report_excel_api__WEBPACK_IMPORTED_MODULE_5__.exportWorkloadByDisciplineExcel)(apiClient, payload.workloadFilters, payload.pagination, output);
                case 'discipline-completion':
                    return (0,_report_excel_api__WEBPACK_IMPORTED_MODULE_5__.exportDisciplineCompletionExcel)(apiClient, payload.disciplineCompletionFilters, payload.pagination, output);
            }
        },
        onSuccess: () => {
            queryClient.invalidateQueries({ queryKey: reportKeys.all });
        },
    });
}
function useDueSoonDDMs(filters, pageNumber, pageSize) {
    const apiClient = (0,_shared_api_query_client__WEBPACK_IMPORTED_MODULE_4__.useApiClient)();
    return (0,_tanstack_react_query__WEBPACK_IMPORTED_MODULE_0__.useQuery)({
        queryKey: reportKeys.dueSoonDDMs(filters, pageNumber, pageSize),
        queryFn: () => (0,_due_soon_ddms_api__WEBPACK_IMPORTED_MODULE_7__.getDueSoonDDMs)(apiClient, filters, { pageNumber, pageSize }),
    });
}
function useWorkloadByDiscipline(filters = {}, pageNumber, pageSize) {
    const apiClient = (0,_shared_api_query_client__WEBPACK_IMPORTED_MODULE_4__.useApiClient)();
    return (0,_tanstack_react_query__WEBPACK_IMPORTED_MODULE_0__.useQuery)({
        queryKey: reportKeys.workloadByDiscipline(filters, pageNumber, pageSize),
        queryFn: () => (0,_workload_by_discipline_api__WEBPACK_IMPORTED_MODULE_8__.getWorkloadByDiscipline)(apiClient, filters, { pageNumber, pageSize }),
        staleTime: 30 * 1000,
        placeholderData: _tanstack_react_query__WEBPACK_IMPORTED_MODULE_2__.keepPreviousData,
    });
}
function useDisciplineCompletion(filters = {}, pageNumber, pageSize) {
    const apiClient = (0,_shared_api_query_client__WEBPACK_IMPORTED_MODULE_4__.useApiClient)();
    return (0,_tanstack_react_query__WEBPACK_IMPORTED_MODULE_0__.useQuery)({
        queryKey: reportKeys.disciplineCompletion(filters, pageNumber, pageSize),
        queryFn: () => (0,_discipline_completion_api__WEBPACK_IMPORTED_MODULE_10__.getDisciplineCompletionChart)(apiClient, filters, { pageNumber, pageSize }),
        staleTime: 30 * 1000,
        placeholderData: _tanstack_react_query__WEBPACK_IMPORTED_MODULE_2__.keepPreviousData,
    });
}


/***/ },

/***/ "./src/entities/report/api/report-excel-api.ts"
/*!*****************************************************!*\
  !*** ./src/entities/report/api/report-excel-api.ts ***!
  \*****************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   exportCurrentDdmsExcel: () => (/* binding */ exportCurrentDdmsExcel),
/* harmony export */   exportDisciplineCompletionExcel: () => (/* binding */ exportDisciplineCompletionExcel),
/* harmony export */   exportDueSoonDdmsExcel: () => (/* binding */ exportDueSoonDdmsExcel),
/* harmony export */   exportReports: () => (/* binding */ exportReports),
/* harmony export */   exportWorkloadByDisciplineExcel: () => (/* binding */ exportWorkloadByDisciplineExcel)
/* harmony export */ });
/* harmony import */ var _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! @shared/config/endpoints */ "./src/shared/config/endpoints.ts");
/* harmony import */ var _current_ddms_api__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! ./current-ddms-api */ "./src/entities/report/api/current-ddms-api.ts");
/* harmony import */ var _discipline_completion_api__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! ./discipline-completion-api */ "./src/entities/report/api/discipline-completion-api.ts");
/* harmony import */ var _due_soon_ddms_api__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! ./due-soon-ddms.api */ "./src/entities/report/api/due-soon-ddms.api.ts");
/* harmony import */ var _excel_export__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! ./excel-export */ "./src/entities/report/api/excel-export.ts");
/* harmony import */ var _workload_by_discipline_api__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! ./workload-by-discipline-api */ "./src/entities/report/api/workload-by-discipline-api.ts");
/**
 * Excel-экспорт по тем же GET, что и таблицы отчётов: query + output (excelBase64).
 */






async function exportCurrentDdmsExcel(apiClient, pagination, output) {
    const ep = _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINTS[_shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.REPORTS_CURRENT_DDMS];
    const params = {
        ...(0,_current_ddms_api__WEBPACK_IMPORTED_MODULE_1__.buildCurrentDdmsParams)(pagination),
        ...(0,_excel_export__WEBPACK_IMPORTED_MODULE_4__.buildExcelOutputQuery)(output),
    };
    const response = await apiClient.get(ep.path, params);
    const fallbackFileName = `CurrentDDMs_report_${new Date().toISOString().slice(0, 10)}.xlsx`;
    return (0,_excel_export__WEBPACK_IMPORTED_MODULE_4__.downloadExcelFromApiResponse)(response, fallbackFileName);
}
async function exportDueSoonDdmsExcel(apiClient, filters, pagination, output) {
    const ep = _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINTS[_shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DUE_SOON_DDMS];
    const params = {
        ...(0,_due_soon_ddms_api__WEBPACK_IMPORTED_MODULE_3__.buildDueSoonDdmsParams)(filters, pagination),
        ...(0,_excel_export__WEBPACK_IMPORTED_MODULE_4__.buildExcelOutputQuery)(output),
    };
    const response = await apiClient.get(ep.path, params);
    const fallbackFileName = `DDMsDueSoon_report_${new Date().toISOString().slice(0, 10)}.xlsx`;
    return (0,_excel_export__WEBPACK_IMPORTED_MODULE_4__.downloadExcelFromApiResponse)(response, fallbackFileName);
}
async function exportWorkloadByDisciplineExcel(apiClient, filters, pagination, output) {
    const ep = _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINTS[_shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.WORKLOAD_BY_DISCIPLINE];
    const params = {
        ...(0,_workload_by_discipline_api__WEBPACK_IMPORTED_MODULE_5__.buildWorkloadParams)(filters, pagination),
        ...(0,_excel_export__WEBPACK_IMPORTED_MODULE_4__.buildExcelOutputQuery)(output),
    };
    const response = await apiClient.get(ep.path, params);
    const fallbackFileName = `WorkloadByDiscipline_report_${new Date().toISOString().slice(0, 10)}.xlsx`;
    return (0,_excel_export__WEBPACK_IMPORTED_MODULE_4__.downloadExcelFromApiResponse)(response, fallbackFileName);
}
async function exportDisciplineCompletionExcel(apiClient, filters, pagination, output) {
    const ep = _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINTS[_shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.DISCIPLINE_COMPLETION_CHART];
    const params = {
        ...(0,_discipline_completion_api__WEBPACK_IMPORTED_MODULE_2__.buildDisciplineCompletionParams)(filters, pagination),
        ...(0,_excel_export__WEBPACK_IMPORTED_MODULE_4__.buildExcelOutputQuery)(output),
    };
    const response = await apiClient.get(ep.path, params);
    const fallbackFileName = `DisciplineCompletion_report_${new Date().toISOString().slice(0, 10)}.xlsx`;
    return (0,_excel_export__WEBPACK_IMPORTED_MODULE_4__.downloadExcelFromApiResponse)(response, fallbackFileName);
}
/** Совместимость: то же, что exportCurrentDdmsExcel. */
async function exportReports(apiClient, pagination, output) {
    return exportCurrentDdmsExcel(apiClient, pagination, output);
}


/***/ },

/***/ "./src/entities/report/api/reports-api.ts"
/*!************************************************!*\
  !*** ./src/entities/report/api/reports-api.ts ***!
  \************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   buildDashboardParams: () => (/* binding */ buildDashboardParams),
/* harmony export */   getReportsDashboard: () => (/* binding */ getReportsDashboard)
/* harmony export */ });
/* harmony import */ var _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! @shared/config/endpoints */ "./src/shared/config/endpoints.ts");
/**
 * API отчётов: дашборд и экспорт. Раздел 4 ФД.
 */

function buildDashboardParams(filters) {
    const params = {};
    if (filters.projectId != null && !Number.isNaN(filters.projectId)) {
        params.projectId = String(filters.projectId);
    }
    if (filters.contractorId != null && !Number.isNaN(filters.contractorId)) {
        params.contractorId = String(filters.contractorId);
    }
    if (filters.contractId != null && !Number.isNaN(filters.contractId)) {
        params.contractId = String(filters.contractId);
    }
    if (filters.disciplineId != null && !Number.isNaN(filters.disciplineId)) {
        params.disciplineId = String(filters.disciplineId);
    }
    if (filters.taskStatus != null) {
        params.taskStatus = filters.taskStatus;
    }
    if (filters.dateFrom != null && filters.dateFrom !== '') {
        params.dateFrom = filters.dateFrom;
    }
    if (filters.dateTo != null && filters.dateTo !== '') {
        params.dateTo = filters.dateTo;
    }
    return params;
}
async function getReportsDashboard(apiClient, filters = {}) {
    const ep = _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINTS[_shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.REPORTS_DASHBOARD];
    const response = await apiClient.get(ep.path, buildDashboardParams(filters));
    const payload = response?.results ?? response;
    return {
        currentDdms: payload?.currentDdms ?? [],
        disciplineCompletion: payload?.disciplineCompletion ?? [],
        ddmsDueSoon: payload?.ddmsDueSoon ?? [],
        workloadByDiscipline: payload?.workloadByDiscipline ?? [],
    };
}


/***/ },

/***/ "./src/entities/report/api/workload-by-discipline-api.ts"
/*!***************************************************************!*\
  !*** ./src/entities/report/api/workload-by-discipline-api.ts ***!
  \***************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   buildWorkloadParams: () => (/* binding */ buildWorkloadParams),
/* harmony export */   getWorkloadByDiscipline: () => (/* binding */ getWorkloadByDiscipline)
/* harmony export */ });
/* harmony import */ var _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! @shared/config/endpoints */ "./src/shared/config/endpoints.ts");

function buildWorkloadParams(filters, pagination) {
    const apiFilters = {};
    if (filters.projectId != null && !Number.isNaN(filters.projectId))
        apiFilters.ProjectID = filters.projectId;
    if (filters.contractorId != null && !Number.isNaN(filters.contractorId))
        apiFilters.ContractorID = filters.contractorId;
    if (filters.contractId != null && !Number.isNaN(filters.contractId))
        apiFilters.ContractID = filters.contractId;
    if (filters.disciplineId != null && !Number.isNaN(filters.disciplineId))
        apiFilters.DisciplineID = filters.disciplineId;
    if (filters.ddmId != null && !Number.isNaN(filters.ddmId))
        apiFilters.DDMID = filters.ddmId;
    if (filters.taskStatus)
        apiFilters.TaskStatus = filters.taskStatus;
    if (filters.dateFrom || filters.dateTo) {
        apiFilters.Date = {
            ...(filters.dateFrom ? { from: filters.dateFrom } : {}),
            ...(filters.dateTo ? { to: filters.dateTo } : {}),
        };
    }
    return {
        filters: JSON.stringify(apiFilters),
        pagination: JSON.stringify({ pageNumber: pagination.pageNumber, pageSize: pagination.pageSize }),
    };
}
function mapWorkloadItem(item) {
    return {
        disciplineId: Number(item.disciplineid ?? 0),
        disciplineName: String(item.disciplinename ?? ''),
        unassigned: Number(item.unassignedtasks ?? 0),
        assignedNotCompleted: Number(item.assignednotcompletedtasks ?? 0),
        completed: Number(item.completedtasks ?? 0),
        overdue: Number(item.overduetasks ?? 0),
        total: Number(item.totaltasks ?? 0),
    };
}
async function getWorkloadByDiscipline(apiClient, filters = {}, pagination) {
    const ep = _shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINTS[_shared_config_endpoints__WEBPACK_IMPORTED_MODULE_0__.API_ENDPOINT_IDS.WORKLOAD_BY_DISCIPLINE];
    const params = buildWorkloadParams(filters, pagination);
    const response = await apiClient.get(ep.path, params);
    const rawRows = response?.results?.data ?? [];
    return {
        rows: rawRows.map(mapWorkloadItem),
        totalCount: response?.results?.totalCount ?? rawRows.length,
    };
}


/***/ },

/***/ "./src/entities/report/index.ts"
/*!**************************************!*\
  !*** ./src/entities/report/index.ts ***!
  \**************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   useCurrentDdms: () => (/* reexport safe */ _api_hooks__WEBPACK_IMPORTED_MODULE_0__.useCurrentDdms),
/* harmony export */   useDisciplineCompletion: () => (/* reexport safe */ _api_hooks__WEBPACK_IMPORTED_MODULE_0__.useDisciplineCompletion),
/* harmony export */   useDueSoonDDMs: () => (/* reexport safe */ _api_hooks__WEBPACK_IMPORTED_MODULE_0__.useDueSoonDDMs),
/* harmony export */   useExportReportsMutation: () => (/* reexport safe */ _api_hooks__WEBPACK_IMPORTED_MODULE_0__.useExportReportsMutation),
/* harmony export */   useReportsAccess: () => (/* reexport safe */ _lib_reports_access__WEBPACK_IMPORTED_MODULE_1__.useReportsAccess),
/* harmony export */   useReportsDashboard: () => (/* reexport safe */ _api_hooks__WEBPACK_IMPORTED_MODULE_0__.useReportsDashboard),
/* harmony export */   useWorkloadByDiscipline: () => (/* reexport safe */ _api_hooks__WEBPACK_IMPORTED_MODULE_0__.useWorkloadByDiscipline)
/* harmony export */ });
/* harmony import */ var _api_hooks__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./api/hooks */ "./src/entities/report/api/hooks.ts");
/* harmony import */ var _lib_reports_access__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! ./lib/reports-access */ "./src/entities/report/lib/reports-access.ts");
/**
 * Entity: отчёты (дашборд DDM по ФД, раздел 4).
 */




/***/ },

/***/ "./src/entities/report/lib/reports-access.ts"
/*!***************************************************!*\
  !*** ./src/entities/report/lib/reports-access.ts ***!
  \***************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   useReportsAccess: () => (/* binding */ useReportsAccess)
/* harmony export */ });
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react */ "./node_modules/react/index.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_0___default = /*#__PURE__*/__webpack_require__.n(react__WEBPACK_IMPORTED_MODULE_0__);
/**
 * Заглушка для проверки прав доступа к вкладке «Отчёты».
 * TODO: после появления REPORTS_ACCESS на бэкенде заменить заглушку вызовом API и использовать canView для скрытия вкладки/контента.
 * По ФД (раздел 2.5, 4): отчёты видят EIS и Discipline Lead Engineers.
 */

function useReportsAccess() {
    return (0,react__WEBPACK_IMPORTED_MODULE_0__.useMemo)(() => ({ canView: true }), []);
}


/***/ },

/***/ "./src/features/report-export/index.ts"
/*!*********************************************!*\
  !*** ./src/features/report-export/index.ts ***!
  \*********************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   ReportExportButton: () => (/* reexport safe */ _ui_ReportExportButton__WEBPACK_IMPORTED_MODULE_0__.ReportExportButton)
/* harmony export */ });
/* harmony import */ var _ui_ReportExportButton__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./ui/ReportExportButton */ "./src/features/report-export/ui/ReportExportButton.tsx");



/***/ },

/***/ "./src/features/report-export/ui/ReportExportButton.tsx"
/*!**************************************************************!*\
  !*** ./src/features/report-export/ui/ReportExportButton.tsx ***!
  \**************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   ReportExportButton: () => (/* binding */ ReportExportButton)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! react */ "./node_modules/react/index.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1___default = /*#__PURE__*/__webpack_require__.n(react__WEBPACK_IMPORTED_MODULE_1__);
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/hooks/dist/esm/use-disclosure.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/button/button.mjs");
/* harmony import */ var _entities_report__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @entities/report */ "./src/entities/report/index.ts");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");
/* harmony import */ var _app_store_appStore__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! @app/store/appStore */ "./src/app/store/appStore.ts");
/* harmony import */ var _ReportExportModal__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! ./ReportExportModal */ "./src/features/report-export/ui/ReportExportModal.tsx");







function ensureXlsxFileName(value) {
    const trimmed = value.trim();
    if (!trimmed)
        return '';
    return trimmed.toLowerCase().endsWith('.xlsx') ? trimmed : `${trimmed}.xlsx`;
}
const TAB_EXPORT_DEFAULTS = {
    'current-ddms': { file: 'CurrentDDMs_report.xlsx', sheet: 'List of current DDMs' },
    'due-soon': { file: 'DDMsDueSoon_report.xlsx', sheet: 'DDMs with due ≤ n days' },
    workload: { file: 'WorkloadByDiscipline_report.xlsx', sheet: 'Current workload by roles' },
    'discipline-completion': { file: 'DisciplineCompletion_report.xlsx', sheet: 'Discipline Completion Chart' },
};
function buildExportPayload(tab, reportsUi) {
    const { workloadFilters, currentDdms, dueSoon, workload, disciplineCompletion } = reportsUi;
    switch (tab) {
        case 'current-ddms':
            return {
                tab: 'current-ddms',
                pagination: { pageNumber: currentDdms.page, pageSize: currentDdms.pageSize },
            };
        case 'due-soon':
            return {
                tab: 'due-soon',
                dueSoon: { ndays: dueSoon.ndays },
                pagination: { pageNumber: dueSoon.page, pageSize: dueSoon.pageSize },
            };
        case 'workload':
            return {
                tab: 'workload',
                workloadFilters,
                pagination: { pageNumber: workload.page, pageSize: workload.pageSize },
            };
        case 'discipline-completion':
            return {
                tab: 'discipline-completion',
                disciplineCompletionFilters: { ddmId: disciplineCompletion.ddmId },
                pagination: { pageNumber: disciplineCompletion.page, pageSize: disciplineCompletion.pageSize },
            };
    }
}
const ReportExportButton = () => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_5__.useT)();
    const modal = (0,_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.useDisclosure)();
    const exportMutation = (0,_entities_report__WEBPACK_IMPORTED_MODULE_4__.useExportReportsMutation)();
    const activeTab = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_6__.useAppStore)((s) => s.reportsUi.activeTab);
    const reportsUi = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_6__.useAppStore)((s) => s.reportsUi);
    const defaults = TAB_EXPORT_DEFAULTS[activeTab];
    const [fileName, setFileName] = (0,react__WEBPACK_IMPORTED_MODULE_1__.useState)(defaults.file);
    const [sheetName, setSheetName] = (0,react__WEBPACK_IMPORTED_MODULE_1__.useState)(defaults.sheet);
    (0,react__WEBPACK_IMPORTED_MODULE_1__.useEffect)(() => {
        const next = TAB_EXPORT_DEFAULTS[activeTab];
        setFileName(next.file);
        setSheetName(next.sheet);
    }, [activeTab]);
    const handleExport = () => {
        const safeFileName = ensureXlsxFileName(fileName);
        if (!safeFileName)
            return;
        const base = buildExportPayload(activeTab, reportsUi);
        exportMutation.mutate({
            ...base,
            output: {
                fileName: safeFileName,
                sheetName: sheetName.trim(),
            },
        }, {
            onSuccess: () => modal.onClose(),
        });
    };
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.Fragment, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Button, { size: "sm", colorScheme: "blue", onClick: modal.onOpen, children: t('reportsExport') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_ReportExportModal__WEBPACK_IMPORTED_MODULE_7__.ReportExportModal, { isOpen: modal.isOpen, isSubmitting: exportMutation.isPending, fileName: fileName, sheetName: sheetName, onClose: modal.onClose, onSubmit: handleExport, onFileNameChange: setFileName, onSheetNameChange: setSheetName })] }));
};


/***/ },

/***/ "./src/features/report-export/ui/ReportExportModal.tsx"
/*!*************************************************************!*\
  !*** ./src/features/report-export/ui/ReportExportModal.tsx ***!
  \*************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   ReportExportModal: () => (/* binding */ ReportExportModal)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/button/button.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/form-control/form-control.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/form-control/form-error.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/form-control/form-label.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/input/input.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/modal/modal-body.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/modal/modal-close-button.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/modal/modal-footer.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_9__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/modal/modal-header.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_10__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/modal/modal-overlay.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_11__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/modal/modal.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_12__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/modal/modal-content.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_13__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/stack/stack.mjs");
/* harmony import */ var _shared_contexts_portal_container__WEBPACK_IMPORTED_MODULE_14__ = __webpack_require__(/*! @shared/contexts/portal-container */ "./src/shared/contexts/portal-container.tsx");



const ReportExportModal = ({ isOpen, isSubmitting = false, fileName, sheetName, onClose, onFileNameChange, onSheetNameChange, onSubmit, }) => {
    const portalContainerRef = (0,_shared_contexts_portal_container__WEBPACK_IMPORTED_MODULE_14__.usePortalContainerRef)();
    const portalProps = portalContainerRef ? { containerRef: portalContainerRef } : undefined;
    const normalizedFileName = fileName.trim();
    const canSubmit = normalizedFileName.length > 0;
    const handleSubmit = () => {
        if (!canSubmit)
            return;
        onSubmit();
    };
    const handleFileNameBlur = () => {
        const trimmed = fileName.trim();
        if (!trimmed)
            return;
        if (!trimmed.toLowerCase().endsWith('.xlsx')) {
            onFileNameChange(`${trimmed}.xlsx`);
            return;
        }
        if (trimmed !== fileName)
            onFileNameChange(trimmed);
    };
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_11__.Modal, { isOpen: isOpen, onClose: onClose, isCentered: true, portalProps: portalProps, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_10__.ModalOverlay, {}), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_12__.ModalContent, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_9__.ModalHeader, { children: "Export report" }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_7__.ModalCloseButton, {}), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.ModalBody, { children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_13__.Stack, { spacing: 4, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.FormControl, { isInvalid: !canSubmit, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.FormLabel, { fontSize: "sm", children: "File name" }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Input, { value: fileName, onChange: (e) => onFileNameChange(e.target.value), onBlur: handleFileNameBlur, placeholder: "CurrentDDMs_report.xlsx" }), !canSubmit ? (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.FormErrorMessage, { children: "File name is required." }) : null] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.FormControl, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.FormLabel, { fontSize: "sm", children: "Sheet name" }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Input, { value: sheetName, onChange: (e) => onSheetNameChange(e.target.value), placeholder: "Actual report" })] })] }) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_8__.ModalFooter, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Button, { variant: "ghost", mr: 3, onClick: onClose, children: "Cancel" }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Button, { colorScheme: "blue", onClick: handleSubmit, isLoading: isSubmitting, isDisabled: !canSubmit, children: "Export" })] })] })] }));
};


/***/ },

/***/ "./src/shared/config/index.ts"
/*!************************************!*\
  !*** ./src/shared/config/index.ts ***!
  \************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   API_ENDPOINTS: () => (/* reexport safe */ _endpoints__WEBPACK_IMPORTED_MODULE_1__.API_ENDPOINTS),
/* harmony export */   API_ENDPOINT_IDS: () => (/* reexport safe */ _endpoints__WEBPACK_IMPORTED_MODULE_1__.API_ENDPOINT_IDS),
/* harmony export */   DICTIONARY_LABEL_KEYS: () => (/* reexport safe */ _dictionaries__WEBPACK_IMPORTED_MODULE_0__.DICTIONARY_LABEL_KEYS),
/* harmony export */   DICTIONARY_TABLE_NAMES: () => (/* reexport safe */ _dictionaries__WEBPACK_IMPORTED_MODULE_0__.DICTIONARY_TABLE_NAMES),
/* harmony export */   ENDPOINT_IDS_WITH_MOCK: () => (/* reexport safe */ _endpoints__WEBPACK_IMPORTED_MODULE_1__.ENDPOINT_IDS_WITH_MOCK),
/* harmony export */   apiEndpointOverrides: () => (/* reexport safe */ _api_overrides__WEBPACK_IMPORTED_MODULE_3__.apiEndpointOverrides),
/* harmony export */   getDefaultApiConfig: () => (/* reexport safe */ _api_config__WEBPACK_IMPORTED_MODULE_2__.getDefaultApiConfig)
/* harmony export */ });
/* harmony import */ var _dictionaries__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./dictionaries */ "./src/shared/config/dictionaries.ts");
/* harmony import */ var _endpoints__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! ./endpoints */ "./src/shared/config/endpoints.ts");
/* harmony import */ var _api_config__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! ./api-config */ "./src/shared/config/api-config.ts");
/* harmony import */ var _api_overrides__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! ./api-overrides */ "./src/shared/config/api-overrides.ts");






/***/ },

/***/ "./src/widgets/ddm-reports/index.ts"
/*!******************************************!*\
  !*** ./src/widgets/ddm-reports/index.ts ***!
  \******************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   ReportsView: () => (/* reexport safe */ _ui_ReportsView__WEBPACK_IMPORTED_MODULE_0__.ReportsView)
/* harmony export */ });
/* harmony import */ var _ui_ReportsView__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./ui/ReportsView */ "./src/widgets/ddm-reports/ui/ReportsView.tsx");



/***/ },

/***/ "./src/widgets/ddm-reports/lib/report-layout.ts"
/*!******************************************************!*\
  !*** ./src/widgets/ddm-reports/lib/report-layout.ts ***!
  \******************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   REPORT_TABLE_BODY_MAX_H: () => (/* binding */ REPORT_TABLE_BODY_MAX_H),
/* harmony export */   REPORT_WIDGET_SCROLL_MAX_H: () => (/* binding */ REPORT_WIDGET_SCROLL_MAX_H)
/* harmony export */ });
/** Макс. высота прокручиваемой области контента в карточках виджетов (кроме шапки карточки). */
const REPORT_WIDGET_SCROLL_MAX_H = 'min(320px, 38vh)';
/** Макс. высота области таблицы Current DDMs (пагинация снаружи скролла). */
const REPORT_TABLE_BODY_MAX_H = 'min(360px, 42vh)';


/***/ },

/***/ "./src/widgets/ddm-reports/ui/CurrentDdmsTable/CurrentDdmsTable.tsx"
/*!**************************************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/CurrentDdmsTable/CurrentDdmsTable.tsx ***!
  \**************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   CurrentDdmsTable: () => (/* binding */ CurrentDdmsTable)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! react */ "./node_modules/react/index.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1___default = /*#__PURE__*/__webpack_require__.n(react__WEBPACK_IMPORTED_MODULE_1__);
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/badge/badge.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/table/table.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/table/tbody.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/table/td.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/table/th.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/table/thead.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_9__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/table/tr.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_10__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/typography/text.mjs");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_11__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");
/* harmony import */ var _shared_ui__WEBPACK_IMPORTED_MODULE_12__ = __webpack_require__(/*! @shared/ui */ "./src/shared/ui/index.ts");
/* harmony import */ var _entities_matrix__WEBPACK_IMPORTED_MODULE_13__ = __webpack_require__(/*! @entities/matrix */ "./src/entities/matrix/index.ts");
/* harmony import */ var _entities_report__WEBPACK_IMPORTED_MODULE_14__ = __webpack_require__(/*! @entities/report */ "./src/entities/report/index.ts");
/* harmony import */ var _app_store_appStore__WEBPACK_IMPORTED_MODULE_15__ = __webpack_require__(/*! @app/store/appStore */ "./src/app/store/appStore.ts");
/* harmony import */ var _lib_report_layout__WEBPACK_IMPORTED_MODULE_16__ = __webpack_require__(/*! ../../lib/report-layout */ "./src/widgets/ddm-reports/lib/report-layout.ts");
/* harmony import */ var _CurrentDdmsTableSkeleton__WEBPACK_IMPORTED_MODULE_17__ = __webpack_require__(/*! ./CurrentDdmsTableSkeleton */ "./src/widgets/ddm-reports/ui/CurrentDdmsTable/CurrentDdmsTableSkeleton.tsx");
/* harmony import */ var _ReportPanelChrome__WEBPACK_IMPORTED_MODULE_18__ = __webpack_require__(/*! ../ReportPanelChrome */ "./src/widgets/ddm-reports/ui/ReportPanelChrome.tsx");











function formatDate(iso) {
    try {
        return new Date(iso).toLocaleDateString();
    }
    catch {
        return iso;
    }
}
function daysRemainingBadgeProps(days) {
    if (days < 0)
        return { bg: 'red.100', color: 'red.700' };
    if (days <= 5)
        return { bg: 'orange.100', color: 'orange.700' };
    if (days <= 14)
        return { bg: 'yellow.100', color: 'yellow.800' };
    return { bg: 'green.100', color: 'green.700' };
}
const COLS = 7;
const CurrentDdmsTable = ({ onDdmSelect }) => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_11__.useT)();
    const page = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_15__.useAppStore)((s) => s.reportsUi.currentDdms.page);
    const pageSize = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_15__.useAppStore)((s) => s.reportsUi.currentDdms.pageSize);
    const setCurrentDdmsPagination = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_15__.useAppStore)((s) => s.setReportsCurrentDdmsPagination);
    const { data, isLoading, error } = (0,_entities_report__WEBPACK_IMPORTED_MODULE_14__.useCurrentDdms)(page, pageSize);
    const rows = data?.rows ?? [];
    const totalCount = data?.totalCount ?? 0;
    const totalPages = Math.max(1, Math.ceil(totalCount / pageSize));
    (0,react__WEBPACK_IMPORTED_MODULE_1__.useEffect)(() => {
        if (page > totalPages)
            setCurrentDdmsPagination({ page: totalPages });
    }, [page, totalPages, setCurrentDdmsPagination]);
    const handleRowClick = (row) => {
        if (!onDdmSelect)
            return;
        if (row.ddmId == null || Number.isNaN(row.ddmId))
            return;
        const params = { ddmId: row.ddmId };
        if (row.projectId != null)
            params.project = String(row.projectId);
        if (row.contractorId != null)
            params.contractor = String(row.contractorId);
        if (row.contractId != null)
            params.contract = String(row.contractId);
        onDdmSelect({
            ...params,
        });
    };
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_ReportPanelChrome__WEBPACK_IMPORTED_MODULE_18__.ReportPanelOuter, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_ReportPanelChrome__WEBPACK_IMPORTED_MODULE_18__.ReportPanelHeading, { title: t('reportsCurrentDdms'), description: t('reportsCurrentDdmsDescription') }), error ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Box, { p: 3, borderRadius: "md", bg: "red.50", borderWidth: 1, borderColor: "red.200", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_10__.Text, { fontSize: "sm", color: "red.600", children: [t('messageError'), ": ", error.message] }) })) : ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Box, { maxH: _lib_report_layout__WEBPACK_IMPORTED_MODULE_16__.REPORT_TABLE_BODY_MAX_H, overflow: "auto", borderWidth: 1, borderRadius: "md", borderColor: "gray.200", pr: 3, sx: { scrollbarGutter: 'stable' }, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Table, { size: "sm", variant: "simple", "aria-label": t('reportsCurrentDdms'), children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_8__.Thead, { position: "sticky", top: 0, bg: "gray.50", zIndex: 1, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_9__.Tr, { borderBottomWidth: "2px", borderBottomColor: "gray.200", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_7__.Th, { children: t('ddmProjectName') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_7__.Th, { children: t('ddmContractor') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_7__.Th, { children: t('reportsDdmStartDate') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_7__.Th, { children: t('reportsPlannedCompletion') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_7__.Th, { children: t('reportsDaysRemaining') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_7__.Th, { children: t('reportsCurrentStatus') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_7__.Th, { children: t('reportsCompletionPercent') })] }) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Tbody, { children: isLoading ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_CurrentDdmsTableSkeleton__WEBPACK_IMPORTED_MODULE_17__.CurrentDdmsTableSkeleton, {})) : rows.length === 0 ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_9__.Tr, { children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Td, { colSpan: COLS, textAlign: "center", color: "gray.500", py: 6, children: t('noData') }) })) : (rows.map((row) => {
                                const d = row.daysRemainingOrOverdue;
                                const dayStyle = daysRemainingBadgeProps(d);
                                const daysLabel = d < 0
                                    ? `${Math.abs(d)} (${t('reportsOverdue')})`
                                    : `${d} ${t('reportsDaysLeft')}`;
                                return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_9__.Tr, { _hover: { bg: 'gray.50' }, cursor: onDdmSelect ? 'pointer' : 'default', onClick: () => handleRowClick(row), children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Td, { children: row.projectName }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Td, { children: row.contractor }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Td, { children: formatDate(row.ddmStartDate) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Td, { children: formatDate(row.plannedCompletionDate) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Td, { children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Badge, { size: "sm", fontWeight: "500", borderRadius: "md", px: 2, py: 0.5, bg: dayStyle.bg, color: dayStyle.color, children: daysLabel }) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Td, { children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_entities_matrix__WEBPACK_IMPORTED_MODULE_13__.MatrixStatusTag, { status: row.currentStatus, size: "sm" }) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Td, { children: [row.completionByDisciplinePercent, "%"] })] }, `${row.ddmId ?? 'x'}-${row.projectName}-${row.ddmStartDate}-${row.contractor}`));
                            })) })] }) })), !error && !isLoading && totalCount > 0 && ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Box, { mt: 3, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_shared_ui__WEBPACK_IMPORTED_MODULE_12__.ListPagination, { currentPage: page, totalCount: totalCount, pageSize: pageSize, onPageChange: (nextPage) => setCurrentDdmsPagination({ page: nextPage }), onPageSizeChange: (size) => {
                        setCurrentDdmsPagination({ pageSize: size, page: 1 });
                    } }) }))] }));
};


/***/ },

/***/ "./src/widgets/ddm-reports/ui/CurrentDdmsTable/CurrentDdmsTableSkeleton.tsx"
/*!**********************************************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/CurrentDdmsTable/CurrentDdmsTableSkeleton.tsx ***!
  \**********************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   CurrentDdmsTableSkeleton: () => (/* binding */ CurrentDdmsTableSkeleton)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/skeleton/skeleton.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/table/td.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/table/tr.mjs");


const SKELETON_ROWS = 6;
const COLS = 7;
const SKELETON_CELL_WIDTHS = ['90%', '75%', '70%', '70%', '50px', '70px', '40px'];
/** Фрагмент строк скелетона для вставки в Tbody CurrentDdmsTable. */
function CurrentDdmsTableSkeleton() {
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.Fragment, { children: Array.from({ length: SKELETON_ROWS }).map((_, i) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Tr, { children: Array.from({ length: COLS }).map((_, j) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Td, { py: 2, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Skeleton, { height: "16px", width: SKELETON_CELL_WIDTHS[j], maxW: "100%" }) }, j))) }, i))) }));
}


/***/ },

/***/ "./src/widgets/ddm-reports/ui/CurrentDdmsTable/index.ts"
/*!**************************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/CurrentDdmsTable/index.ts ***!
  \**************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   CurrentDdmsTable: () => (/* reexport safe */ _CurrentDdmsTable__WEBPACK_IMPORTED_MODULE_0__.CurrentDdmsTable),
/* harmony export */   CurrentDdmsTableSkeleton: () => (/* reexport safe */ _CurrentDdmsTableSkeleton__WEBPACK_IMPORTED_MODULE_1__.CurrentDdmsTableSkeleton)
/* harmony export */ });
/* harmony import */ var _CurrentDdmsTable__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./CurrentDdmsTable */ "./src/widgets/ddm-reports/ui/CurrentDdmsTable/CurrentDdmsTable.tsx");
/* harmony import */ var _CurrentDdmsTableSkeleton__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! ./CurrentDdmsTableSkeleton */ "./src/widgets/ddm-reports/ui/CurrentDdmsTable/CurrentDdmsTableSkeleton.tsx");




/***/ },

/***/ "./src/widgets/ddm-reports/ui/DdmsDueSoonList/DdmsDueSoonList.tsx"
/*!************************************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/DdmsDueSoonList/DdmsDueSoonList.tsx ***!
  \************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DdmsDueSoonList: () => (/* binding */ DdmsDueSoonList)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! react */ "./node_modules/react/index.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1___default = /*#__PURE__*/__webpack_require__.n(react__WEBPACK_IMPORTED_MODULE_1__);
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/input/input.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/link/link.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/stack/h-stack.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/typography/text.mjs");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");
/* harmony import */ var _entities_report__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! @entities/report */ "./src/entities/report/index.ts");
/* harmony import */ var _app_store_appStore__WEBPACK_IMPORTED_MODULE_9__ = __webpack_require__(/*! @app/store/appStore */ "./src/app/store/appStore.ts");
/* harmony import */ var _lib_report_layout__WEBPACK_IMPORTED_MODULE_10__ = __webpack_require__(/*! ../../lib/report-layout */ "./src/widgets/ddm-reports/lib/report-layout.ts");
/* harmony import */ var _ReportPanelChrome__WEBPACK_IMPORTED_MODULE_11__ = __webpack_require__(/*! ../ReportPanelChrome */ "./src/widgets/ddm-reports/ui/ReportPanelChrome.tsx");
/* harmony import */ var _DdmsDueSoonListSkeleton__WEBPACK_IMPORTED_MODULE_12__ = __webpack_require__(/*! ./DdmsDueSoonListSkeleton */ "./src/widgets/ddm-reports/ui/DdmsDueSoonList/DdmsDueSoonListSkeleton.tsx");
/* harmony import */ var _shared_ui__WEBPACK_IMPORTED_MODULE_13__ = __webpack_require__(/*! @shared/ui */ "./src/shared/ui/index.ts");










function formatDate(iso) {
    try {
        return new Date(iso).toLocaleDateString();
    }
    catch {
        return iso;
    }
}
const DdmsDueSoonList = ({ onDdmSelect, }) => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_7__.useT)();
    const page = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_9__.useAppStore)((s) => s.reportsUi.dueSoon.page);
    const pageSize = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_9__.useAppStore)((s) => s.reportsUi.dueSoon.pageSize);
    const ndays = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_9__.useAppStore)((s) => s.reportsUi.dueSoon.ndays);
    const setDueSoonState = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_9__.useAppStore)((s) => s.setReportsDueSoonState);
    const filters = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => ({ ndays }), [ndays]);
    const filtersKey = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => JSON.stringify(filters ?? {}), [filters]);
    (0,react__WEBPACK_IMPORTED_MODULE_1__.useEffect)(() => {
        setDueSoonState({ page: 1 });
    }, [filtersKey, setDueSoonState]);
    const { data, isLoading, error } = (0,_entities_report__WEBPACK_IMPORTED_MODULE_8__.useDueSoonDDMs)(filters ?? {}, page, pageSize);
    const rows = data?.rows ?? [];
    const totalCount = data?.totalCount ?? 0;
    const handleClick = (row) => {
        if (onDdmSelect)
            onDdmSelect({
                ddmId: row.ddmId,
            });
    };
    const handlePageChange = (newPage) => setDueSoonState({ page: newPage });
    const filtersBlock = ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.HStack, { spacing: 2, align: "center", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Text, { fontSize: "xs", color: "gray.600", minW: "120px", children: "Days horizon" }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Input, { type: "number", size: "sm", maxW: "140px", min: 0, value: String(ndays), onChange: (e) => {
                    const next = Number(e.target.value);
                    setDueSoonState({ ndays: Number.isNaN(next) ? 0 : Math.max(0, next), page: 1 });
                }, bg: "white" })] }));
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_ReportPanelChrome__WEBPACK_IMPORTED_MODULE_11__.ReportPanelOuter, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_ReportPanelChrome__WEBPACK_IMPORTED_MODULE_11__.ReportPanelHeading, { title: t('reportsDueSoon'), description: t('reportsDueSoonDescription') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { mb: 3, children: filtersBlock }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { maxH: _lib_report_layout__WEBPACK_IMPORTED_MODULE_10__.REPORT_WIDGET_SCROLL_MAX_H, overflowY: "auto", pr: 3, sx: { scrollbarGutter: 'stable' }, children: isLoading ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_DdmsDueSoonListSkeleton__WEBPACK_IMPORTED_MODULE_12__.DdmsDueSoonListSkeleton, {})) : error ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Text, { color: "red.500", fontSize: "sm", children: t('messageError') })) : rows.length === 0 ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Text, { color: "gray.500", fontSize: "sm", children: t('noData') })) : ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { gap: 4, children: [rows.map((row) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { p: 2, mb: 2, borderRadius: "md", bg: row.overdue ? 'red.50' : 'yellow.50', borderLeftWidth: "4px", borderLeftColor: row.overdue ? 'red.400' : 'yellow.400', children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Link, { fontSize: "sm", onClick: () => handleClick(row), cursor: "pointer", _hover: { textDecoration: 'underline' }, children: [row.projectName, " - DDM ", row.ddmId] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_6__.Text, { fontSize: "xs", color: "gray.600", mt: 1, children: [t('reportsDueDate'), ": ", formatDate(row.dueDate), row.overdue ? ` (${t('reportsOverdue')})` : ` — ${row.daysLeft} ${t('reportsDaysLeft')}`] })] }, `${row.ddmId}-${row.ddmId}`))), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_shared_ui__WEBPACK_IMPORTED_MODULE_13__.ListPagination, { currentPage: page, totalCount: totalCount, onPageSizeChange: (n) => setDueSoonState({ pageSize: n, page: 1 }), onPageChange: handlePageChange, pageSize: pageSize })] })) })] }));
};


/***/ },

/***/ "./src/widgets/ddm-reports/ui/DdmsDueSoonList/DdmsDueSoonListSkeleton.tsx"
/*!********************************************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/DdmsDueSoonList/DdmsDueSoonListSkeleton.tsx ***!
  \********************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DdmsDueSoonListSkeleton: () => (/* binding */ DdmsDueSoonListSkeleton)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/skeleton/skeleton.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/stack/v-stack.mjs");


function DdmsDueSoonListSkeleton() {
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.VStack, { spacing: 2, align: "stretch", children: Array.from({ length: 5 }).map((_, i) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { p: 2, borderRadius: "md", bg: "gray.50", borderLeftWidth: "4px", borderLeftColor: "gray.300", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Skeleton, { height: "16px", width: "85%", mb: 1 }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Skeleton, { height: "12px", width: "60%" })] }, i))) }));
}


/***/ },

/***/ "./src/widgets/ddm-reports/ui/DdmsDueSoonList/index.ts"
/*!*************************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/DdmsDueSoonList/index.ts ***!
  \*************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DdmsDueSoonList: () => (/* reexport safe */ _DdmsDueSoonList__WEBPACK_IMPORTED_MODULE_0__.DdmsDueSoonList),
/* harmony export */   DdmsDueSoonListSkeleton: () => (/* reexport safe */ _DdmsDueSoonListSkeleton__WEBPACK_IMPORTED_MODULE_1__.DdmsDueSoonListSkeleton)
/* harmony export */ });
/* harmony import */ var _DdmsDueSoonList__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./DdmsDueSoonList */ "./src/widgets/ddm-reports/ui/DdmsDueSoonList/DdmsDueSoonList.tsx");
/* harmony import */ var _DdmsDueSoonListSkeleton__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! ./DdmsDueSoonListSkeleton */ "./src/widgets/ddm-reports/ui/DdmsDueSoonList/DdmsDueSoonListSkeleton.tsx");




/***/ },

/***/ "./src/widgets/ddm-reports/ui/DisciplineCompletionChart/DisciplineCompletionChart.tsx"
/*!********************************************************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/DisciplineCompletionChart/DisciplineCompletionChart.tsx ***!
  \********************************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DisciplineCompletionChart: () => (/* binding */ DisciplineCompletionChart)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! react */ "./node_modules/react/index.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1___default = /*#__PURE__*/__webpack_require__.n(react__WEBPACK_IMPORTED_MODULE_1__);
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/stack/v-stack.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/typography/text.mjs");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");
/* harmony import */ var _lib_report_layout__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! ../../lib/report-layout */ "./src/widgets/ddm-reports/lib/report-layout.ts");
/* harmony import */ var _DisciplineCompletionChartSkeleton__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! ./DisciplineCompletionChartSkeleton */ "./src/widgets/ddm-reports/ui/DisciplineCompletionChart/DisciplineCompletionChartSkeleton.tsx");






/** Фиксированная строка под процент — одинаковая высота колонок */
const PERCENT_ROW_HEIGHT_PX = 24;
/** Высота трека столбца (0–100 %) */
const BAR_AREA_HEIGHT_PX = 168;
/** Минимум под подпись дисциплины (2 строки + отступы) */
const LABEL_AREA_MIN_HEIGHT_PX = 64;
function barFill(row) {
    if (row.isOverdue)
        return 'red.400';
    if (row.isZero)
        return 'gray.300';
    return 'blue.400';
}
const DisciplineCompletionChart = ({ data, isLoading = false, }) => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_5__.useT)();
    const rows = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => data, [data]);
    const body = isLoading ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_DisciplineCompletionChartSkeleton__WEBPACK_IMPORTED_MODULE_7__.DisciplineCompletionChartSkeleton, {})) : data.length === 0 ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { color: "gray.500", fontSize: "sm", children: t('noData') })) : ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { role: "img", "aria-label": t('reportsDisciplineCompletion'), pt: 2, pb: 6, px: 2, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { display: "flex", flexWrap: "wrap", alignItems: "flex-start", gap: { base: 2, md: 3 }, children: rows.map((row) => {
                const fill = barFill(row);
                const pct = Math.min(100, Math.max(0, row.percentCompleted));
                return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.VStack, { spacing: 0, align: "center", flex: "1 1 0", minW: { base: '52px', sm: '64px' }, maxW: "96px", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { h: `${PERCENT_ROW_HEIGHT_PX}px`, w: "100%", flexShrink: 0, display: "flex", alignItems: "center", justifyContent: "center", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { fontSize: "xs", fontWeight: "700", color: row.isOverdue ? 'red.600' : row.isZero ? 'gray.500' : 'blue.600', lineHeight: "1.2", noOfLines: 1, children: [row.percentCompleted, "%"] }) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { h: `${BAR_AREA_HEIGHT_PX}px`, minH: `${BAR_AREA_HEIGHT_PX}px`, maxH: `${BAR_AREA_HEIGHT_PX}px`, w: "100%", maxW: "56px", mx: "auto", flexShrink: 0, borderRadius: "md", bg: "gray.100", borderWidth: "1px", borderColor: "gray.200", display: "flex", flexDirection: "column", justifyContent: "flex-end", overflow: "hidden", boxSizing: "border-box", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { w: "100%", h: `${pct}%`, minH: pct > 0 ? '6px' : 0, maxH: "100%", bg: fill, borderTopRadius: "md", flexShrink: 0, transition: "height 0.2s ease-out", title: `${row.disciplineName}: ${row.percentCompleted}%` }) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { minH: `${LABEL_AREA_MIN_HEIGHT_PX}px`, w: "100%", flexShrink: 0, pt: 3, pb: 2, px: 1.5, display: "flex", alignItems: "flex-start", justifyContent: "center", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { fontSize: "xs", color: "gray.600", textAlign: "center", noOfLines: 2, lineHeight: "1.35", w: "100%", title: row.disciplineName, children: [row.disciplineName, row.isOverdue ? ` (${t('reportsOverdue')})` : ''] }) })] }, row.disciplineId));
            }) }) }));
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { maxH: _lib_report_layout__WEBPACK_IMPORTED_MODULE_6__.REPORT_WIDGET_SCROLL_MAX_H, overflowY: "auto", pr: 3, sx: { scrollbarGutter: 'stable' }, children: body }));
};


/***/ },

/***/ "./src/widgets/ddm-reports/ui/DisciplineCompletionChart/DisciplineCompletionChartSkeleton.tsx"
/*!****************************************************************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/DisciplineCompletionChart/DisciplineCompletionChartSkeleton.tsx ***!
  \****************************************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DisciplineCompletionChartSkeleton: () => (/* binding */ DisciplineCompletionChartSkeleton)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/skeleton/skeleton.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/stack/h-stack.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/stack/v-stack.mjs");


const PERCENT_ROW_HEIGHT_PX = 24;
const BAR_AREA_HEIGHT_PX = 168;
const LABEL_AREA_MIN_HEIGHT_PX = 64;
function DisciplineCompletionChartSkeleton() {
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.HStack, { align: "flex-start", spacing: { base: 2, md: 3 }, minW: "min-content", pt: 2, pb: 6, px: 2, children: Array.from({ length: 6 }).map((_, i) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.VStack, { spacing: 0, align: "center", flex: "1 1 0", minW: { base: '52px', sm: '64px' }, maxW: "96px", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { h: `${PERCENT_ROW_HEIGHT_PX}px`, w: "100%", flexShrink: 0, display: "flex", alignItems: "center", justifyContent: "center", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Skeleton, { height: "14px", width: "36px", borderRadius: "sm" }) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Skeleton, { height: `${BAR_AREA_HEIGHT_PX}px`, minH: `${BAR_AREA_HEIGHT_PX}px`, maxH: `${BAR_AREA_HEIGHT_PX}px`, width: "100%", maxW: "56px", flexShrink: 0, borderRadius: "md", startColor: "gray.100", endColor: "gray.200" }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { minH: `${LABEL_AREA_MIN_HEIGHT_PX}px`, w: "100%", flexShrink: 0, pt: 3, pb: 2, px: 1.5, display: "flex", alignItems: "flex-start", justifyContent: "center", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Skeleton, { height: "36px", width: "100%", borderRadius: "sm" }) })] }, i))) }));
}


/***/ },

/***/ "./src/widgets/ddm-reports/ui/DisciplineCompletionChart/DisciplineCompletionPanel.tsx"
/*!********************************************************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/DisciplineCompletionChart/DisciplineCompletionPanel.tsx ***!
  \********************************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DisciplineCompletionPanel: () => (/* binding */ DisciplineCompletionPanel)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! react */ "./node_modules/react/index.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1___default = /*#__PURE__*/__webpack_require__.n(react__WEBPACK_IMPORTED_MODULE_1__);
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/input/input.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/stack/h-stack.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/typography/text.mjs");
/* harmony import */ var _entities_report__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! @entities/report */ "./src/entities/report/index.ts");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");
/* harmony import */ var _app_store_appStore__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! @app/store/appStore */ "./src/app/store/appStore.ts");
/* harmony import */ var _shared_ui__WEBPACK_IMPORTED_MODULE_9__ = __webpack_require__(/*! @shared/ui */ "./src/shared/ui/index.ts");
/* harmony import */ var _ReportPanelChrome__WEBPACK_IMPORTED_MODULE_10__ = __webpack_require__(/*! ../ReportPanelChrome */ "./src/widgets/ddm-reports/ui/ReportPanelChrome.tsx");
/* harmony import */ var _DisciplineCompletionChart__WEBPACK_IMPORTED_MODULE_11__ = __webpack_require__(/*! ./DisciplineCompletionChart */ "./src/widgets/ddm-reports/ui/DisciplineCompletionChart/DisciplineCompletionChart.tsx");









const DisciplineCompletionPanel = () => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_7__.useT)();
    const scope = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_8__.useAppStore)((s) => s.scope);
    const page = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_8__.useAppStore)((s) => s.reportsUi.disciplineCompletion.page);
    const pageSize = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_8__.useAppStore)((s) => s.reportsUi.disciplineCompletion.pageSize);
    const ddmId = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_8__.useAppStore)((s) => s.reportsUi.disciplineCompletion.ddmId);
    const setPagination = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_8__.useAppStore)((s) => s.setReportsDisciplineCompletionPagination);
    const setDdmId = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_8__.useAppStore)((s) => s.setReportsDisciplineCompletionDdmId);
    (0,react__WEBPACK_IMPORTED_MODULE_1__.useEffect)(() => {
        if (scope?.ddmId != null)
            setDdmId(scope.ddmId);
    }, [scope?.ddmId, setDdmId]);
    const query = (0,_entities_report__WEBPACK_IMPORTED_MODULE_6__.useDisciplineCompletion)({ ddmId }, page, pageSize);
    const ddmFilter = ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.HStack, { spacing: 2, align: "center", flexWrap: "wrap", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_5__.Text, { fontSize: "xs", color: "gray.600", minW: "100px", children: t('matrixRunWfFieldDdmId') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Input, { type: "number", size: "sm", maxW: "200px", bg: "white", borderColor: "gray.200", placeholder: t('matrixRunWfFieldDdmId'), value: ddmId != null && !Number.isNaN(ddmId) ? String(ddmId) : '', onChange: (e) => {
                    const v = e.target.value;
                    if (v === '') {
                        setDdmId(undefined);
                        return;
                    }
                    const n = Number(v);
                    if (!Number.isNaN(n))
                        setDdmId(n);
                } })] }));
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_ReportPanelChrome__WEBPACK_IMPORTED_MODULE_10__.ReportPanelOuter, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_ReportPanelChrome__WEBPACK_IMPORTED_MODULE_10__.ReportPanelHeading, { title: t('reportsDisciplineCompletion'), description: t('reportsDisciplineCompletionDescription') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { mb: 3, children: ddmFilter }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_DisciplineCompletionChart__WEBPACK_IMPORTED_MODULE_11__.DisciplineCompletionChart, { data: query.data?.rows ?? [], isLoading: query.isLoading }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { mt: 3, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_shared_ui__WEBPACK_IMPORTED_MODULE_9__.ListPagination, { currentPage: page, pageSize: pageSize, totalCount: query.data?.totalCount ?? 0, onPageChange: (nextPage) => setPagination({ page: nextPage }), onPageSizeChange: (size) => setPagination({ pageSize: size, page: 1 }) }) })] }));
};


/***/ },

/***/ "./src/widgets/ddm-reports/ui/DisciplineCompletionChart/index.ts"
/*!***********************************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/DisciplineCompletionChart/index.ts ***!
  \***********************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   DisciplineCompletionChart: () => (/* reexport safe */ _DisciplineCompletionChart__WEBPACK_IMPORTED_MODULE_0__.DisciplineCompletionChart),
/* harmony export */   DisciplineCompletionChartSkeleton: () => (/* reexport safe */ _DisciplineCompletionChartSkeleton__WEBPACK_IMPORTED_MODULE_1__.DisciplineCompletionChartSkeleton),
/* harmony export */   DisciplineCompletionPanel: () => (/* reexport safe */ _DisciplineCompletionPanel__WEBPACK_IMPORTED_MODULE_2__.DisciplineCompletionPanel)
/* harmony export */ });
/* harmony import */ var _DisciplineCompletionChart__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./DisciplineCompletionChart */ "./src/widgets/ddm-reports/ui/DisciplineCompletionChart/DisciplineCompletionChart.tsx");
/* harmony import */ var _DisciplineCompletionChartSkeleton__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! ./DisciplineCompletionChartSkeleton */ "./src/widgets/ddm-reports/ui/DisciplineCompletionChart/DisciplineCompletionChartSkeleton.tsx");
/* harmony import */ var _DisciplineCompletionPanel__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! ./DisciplineCompletionPanel */ "./src/widgets/ddm-reports/ui/DisciplineCompletionChart/DisciplineCompletionPanel.tsx");





/***/ },

/***/ "./src/widgets/ddm-reports/ui/ReportPanelChrome.tsx"
/*!**********************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/ReportPanelChrome.tsx ***!
  \**********************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   ReportPanelHeading: () => (/* binding */ ReportPanelHeading),
/* harmony export */   ReportPanelOuter: () => (/* binding */ ReportPanelOuter)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/typography/text.mjs");


/** Внешняя белая карточка отчёта — как у «List of current DDMs». */
const ReportPanelOuter = ({ children, ...rest }) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { borderWidth: 1, borderRadius: "md", p: 4, bg: "white", borderColor: "gray.200", ...rest, children: children }));
/** Заголовок и описание отчёта — единые отступы на всех вкладках. */
const ReportPanelHeading = ({ title, description, }) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.Fragment, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Text, { fontSize: "sm", fontWeight: "600", mb: 1, children: title }), description ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Text, { fontSize: "xs", color: "gray.600", mb: 3, children: description })) : null] }));


/***/ },

/***/ "./src/widgets/ddm-reports/ui/ReportsFilters.tsx"
/*!*******************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/ReportsFilters.tsx ***!
  \*******************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   ReportsFilters: () => (/* binding */ ReportsFilters)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/grid/simple-grid.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/input/input.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/typography/text.mjs");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");
/* harmony import */ var _entities_dictionaries_project__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! @entities/dictionaries/project */ "./src/entities/dictionaries/project/index.ts");
/* harmony import */ var _entities_dictionaries_contractor__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! @entities/dictionaries/contractor */ "./src/entities/dictionaries/contractor/index.ts");
/* harmony import */ var _entities_dictionaries_contract__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! @entities/dictionaries/contract */ "./src/entities/dictionaries/contract/index.ts");
/* harmony import */ var _entities_dictionaries_discipline__WEBPACK_IMPORTED_MODULE_9__ = __webpack_require__(/*! @entities/dictionaries/discipline */ "./src/entities/dictionaries/discipline/index.ts");
/* harmony import */ var _shared_ui__WEBPACK_IMPORTED_MODULE_10__ = __webpack_require__(/*! @shared/ui */ "./src/shared/ui/index.ts");
/* harmony import */ var _app_store_appStore__WEBPACK_IMPORTED_MODULE_11__ = __webpack_require__(/*! @app/store/appStore */ "./src/app/store/appStore.ts");









const TASK_STATUS_OPTIONS = [
    { value: '', label: 'All' },
    { value: 'assigned', label: 'Assigned' },
    { value: 'not_assigned', label: 'Not assigned' },
    { value: 'completed', label: 'Completed' },
    { value: 'overdue', label: 'Overdue' },
];
const ReportsFilters = ({ ddmInput = '', onDdmInputChange }) => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_5__.useT)();
    const filters = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_11__.useAppStore)((s) => s.reportsUi.workloadFilters);
    const setReportsWorkloadFilters = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_11__.useAppStore)((s) => s.setReportsWorkloadFilters);
    const onFilterChange = (key, value) => {
        setReportsWorkloadFilters({ ...filters, [key]: value });
    };
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { p: 4, borderRadius: "lg", borderWidth: 1, borderColor: "gray.200", bg: "gray.50", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { fontSize: "sm", fontWeight: "600", color: "gray.600", mb: 3, children: t('ddmFilters') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.SimpleGrid, { columns: { base: 1, md: 2, lg: 6 }, spacing: 4, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { as: "label", fontSize: "xs", color: "gray.500", mb: 1, display: "block", children: t('ddmProject') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_entities_dictionaries_project__WEBPACK_IMPORTED_MODULE_6__.ProjectSelect, { placeholder: t('ddmProject'), value: filters.projectId != null ? String(filters.projectId) : '', onChange: (val) => onFilterChange('projectId', val ? Number(val) : undefined), size: "sm" })] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { as: "label", fontSize: "xs", color: "gray.500", mb: 1, display: "block", children: t('ddmContractor') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_entities_dictionaries_contractor__WEBPACK_IMPORTED_MODULE_7__.ContractorSelect, { placeholder: t('ddmContractor'), value: filters.contractorId != null ? String(filters.contractorId) : '', onChange: (val) => onFilterChange('contractorId', val ? Number(val) : undefined), size: "sm" })] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { as: "label", fontSize: "xs", color: "gray.500", mb: 1, display: "block", children: t('ddmContract') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_entities_dictionaries_contract__WEBPACK_IMPORTED_MODULE_8__.ContractSelect, { placeholder: t('ddmContract'), value: filters.contractId != null ? String(filters.contractId) : '', onChange: (val) => onFilterChange('contractId', val ? Number(val) : undefined), size: "sm" })] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { as: "label", fontSize: "xs", color: "gray.500", mb: 1, display: "block", children: t('labelDisciplines') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_entities_dictionaries_discipline__WEBPACK_IMPORTED_MODULE_9__.DisciplineSelect, { placeholder: t('labelDisciplines'), value: filters.disciplineId != null ? String(filters.disciplineId) : '', onChange: (val) => onFilterChange('disciplineId', val ? Number(val) : undefined), size: "sm" })] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { as: "label", fontSize: "xs", color: "gray.500", mb: 1, display: "block", children: t('reportTaskStatus') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_shared_ui__WEBPACK_IMPORTED_MODULE_10__.DropdownSelect, { options: TASK_STATUS_OPTIONS, value: filters.taskStatus ?? '', onChange: (val) => onFilterChange('taskStatus', (val || undefined)), placeholder: t('ddmFilterAll'), size: "sm" })] }), onDdmInputChange ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { as: "label", fontSize: "xs", color: "gray.500", mb: 1, display: "block", children: t('matrixRunWfFieldDdmId') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Input, { type: "number", size: "sm", bg: "white", placeholder: t('matrixRunWfFieldDdmId'), value: ddmInput, onChange: (e) => onDdmInputChange(e.target.value) })] })) : null, (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { as: "label", fontSize: "xs", color: "gray.500", mb: 1, display: "block", children: t('labelDateFrom') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Input, { type: "date", size: "sm", value: filters.dateFrom ?? '', onChange: (e) => onFilterChange('dateFrom', e.target.value || undefined), bg: "white" })] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { as: "label", fontSize: "xs", color: "gray.500", mb: 1, display: "block", children: t('labelDateTo') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Input, { type: "date", size: "sm", value: filters.dateTo ?? '', onChange: (e) => onFilterChange('dateTo', e.target.value || undefined), bg: "white" })] })] })] }));
};


/***/ },

/***/ "./src/widgets/ddm-reports/ui/ReportsView.tsx"
/*!****************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/ReportsView.tsx ***!
  \****************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   ReportsView: () => (/* binding */ ReportsView)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/stack/stack.mjs");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");
/* harmony import */ var _app_store_appStore__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @app/store/appStore */ "./src/app/store/appStore.ts");
/* harmony import */ var _features_report_export__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @features/report-export */ "./src/features/report-export/index.ts");
/* harmony import */ var _CurrentDdmsTable__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! ./CurrentDdmsTable */ "./src/widgets/ddm-reports/ui/CurrentDdmsTable/index.ts");
/* harmony import */ var _DisciplineCompletionChart__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! ./DisciplineCompletionChart */ "./src/widgets/ddm-reports/ui/DisciplineCompletionChart/index.ts");
/* harmony import */ var _DdmsDueSoonList__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! ./DdmsDueSoonList */ "./src/widgets/ddm-reports/ui/DdmsDueSoonList/index.ts");
/* harmony import */ var _WorkloadByDisciplineChart__WEBPACK_IMPORTED_MODULE_9__ = __webpack_require__(/*! ./WorkloadByDisciplineChart */ "./src/widgets/ddm-reports/ui/WorkloadByDisciplineChart/index.ts");









const REPORT_SIDEBAR_WIDTH = '300px';
const REPORT_SIDEBAR_ITEMS = [
    { id: 'current-ddms', labelKey: 'reportsCurrentDdms' },
    { id: 'discipline-completion', labelKey: 'reportsDisciplineCompletion' },
    { id: 'due-soon', labelKey: 'reportsDueSoon' },
    { id: 'workload', labelKey: 'reportsWorkload' },
];
const ReportsView = ({ onDdmSelect }) => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_3__.useT)();
    const activeTab = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_4__.useAppStore)((s) => s.reportsUi.activeTab);
    const setReportsActiveTab = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_4__.useAppStore)((s) => s.setReportsActiveTab);
    let activePanel = null;
    switch (activeTab) {
        case 'current-ddms':
            activePanel = (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_CurrentDdmsTable__WEBPACK_IMPORTED_MODULE_6__.CurrentDdmsTable, { onDdmSelect: onDdmSelect });
            break;
        case 'discipline-completion':
            activePanel = (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_DisciplineCompletionChart__WEBPACK_IMPORTED_MODULE_7__.DisciplineCompletionPanel, {});
            break;
        case 'due-soon':
            activePanel = (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_DdmsDueSoonList__WEBPACK_IMPORTED_MODULE_8__.DdmsDueSoonList, { onDdmSelect: onDdmSelect });
            break;
        case 'workload':
            activePanel = (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_WorkloadByDisciplineChart__WEBPACK_IMPORTED_MODULE_9__.WorkloadByDisciplinePanel, {});
            break;
        default:
            activePanel = null;
    }
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Stack, { spacing: 4, minHeight: 0, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { display: "flex", justifyContent: "flex-end", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_features_report_export__WEBPACK_IMPORTED_MODULE_5__.ReportExportButton, {}) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Stack, { direction: { base: 'column', md: 'row' }, spacing: 4, align: "flex-start", minHeight: 0, flex: 1, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { p: 4, borderRadius: "md", w: REPORT_SIDEBAR_WIDTH, flexShrink: 0, bg: "white", borderWidth: "1px", borderColor: "gray.200", children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Stack, { direction: "column", gap: 2, children: REPORT_SIDEBAR_ITEMS.map((item) => {
                                    const isSelected = item.id === activeTab;
                                    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { p: 2, borderRadius: "md", cursor: "pointer", transition: "background-color 0.15s, border-color 0.15s", bg: isSelected ? 'blue.50' : 'gray.50', borderWidth: "1px", borderColor: isSelected ? 'blue.500' : 'gray.200', _hover: !isSelected ? { bg: 'gray.100', borderColor: 'gray.300' } : undefined, onClick: () => setReportsActiveTab(item.id), children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { fontSize: "sm", fontWeight: isSelected ? 600 : 400, color: isSelected ? 'gray.800' : 'gray.500', children: t(item.labelKey) }) }, item.id));
                                }) }) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { flex: 1, minW: 0, children: activePanel })] })] }) }));
};


/***/ },

/***/ "./src/widgets/ddm-reports/ui/WorkloadByDisciplineChart/WorkloadByDisciplineChart.tsx"
/*!********************************************************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/WorkloadByDisciplineChart/WorkloadByDisciplineChart.tsx ***!
  \********************************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   WorkloadByDisciplineChart: () => (/* binding */ WorkloadByDisciplineChart)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/grid/simple-grid.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/stack/h-stack.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/typography/text.mjs");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");
/* harmony import */ var _lib_report_layout__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! ../../lib/report-layout */ "./src/widgets/ddm-reports/lib/report-layout.ts");
/* harmony import */ var _WorkloadByDisciplineChartSkeleton__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! ./WorkloadByDisciplineChartSkeleton */ "./src/widgets/ddm-reports/ui/WorkloadByDisciplineChart/WorkloadByDisciplineChartSkeleton.tsx");





const MAX_CARDS = 12;
function workloadVisibleTotal(row) {
    return row.unassigned + row.assignedNotCompleted + row.completed + row.overdue;
}
function WorkloadCard({ row, t, }) {
    const u = row.unassigned;
    const a = row.assignedNotCompleted;
    const o = row.overdue;
    const c = row.completed;
    const total = workloadVisibleTotal(row);
    if (total === 0)
        return null;
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { borderWidth: "1px", borderRadius: "md", p: 3, bg: "gray.50", borderColor: "gray.200", minW: 0, minH: "132px", display: "flex", flexDirection: "column", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { fontSize: "sm", fontWeight: "600", noOfLines: 1, title: row.disciplineName, mb: 2, children: row.disciplineName }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.HStack, { spacing: 0, h: "12px", borderRadius: "sm", overflow: "hidden", align: "stretch", mb: 2, children: [u > 0 && (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { flex: u, minW: "2px", bg: "gray.300" }), a > 0 && (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { flex: a, minW: "2px", bg: "orange.300" }), o > 0 && (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { flex: o, minW: "2px", bg: "red.400" }), c > 0 && (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { flex: c, minW: "2px", bg: "green.400" })] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.HStack, { spacing: 3, fontSize: "sm", color: "gray.600", flexWrap: "wrap", rowGap: 1, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.HStack, { spacing: 1, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { w: "8px", h: "8px", bg: "gray.300", borderRadius: "sm", flexShrink: 0 }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("span", { children: u })] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.HStack, { spacing: 1, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { w: "8px", h: "8px", bg: "orange.300", borderRadius: "sm", flexShrink: 0 }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("span", { children: a })] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.HStack, { spacing: 1, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { w: "8px", h: "8px", bg: "red.400", borderRadius: "sm", flexShrink: 0 }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("span", { children: o })] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.HStack, { spacing: 1, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { w: "8px", h: "8px", bg: "green.400", borderRadius: "sm", flexShrink: 0 }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("span", { children: c })] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { as: "span", color: "gray.500", fontSize: "xs", children: t('reportsWorkloadTasksTotal', String(total)) })] })] }));
}
const WorkloadByDisciplineChart = ({ data, isLoading = false, }) => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_5__.useT)();
    const rows = data.filter((row) => workloadVisibleTotal(row) > 0).slice(0, MAX_CARDS);
    const legend = ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.HStack, { spacing: 3, mb: 3, fontSize: "xs", color: "gray.600", flexWrap: "wrap", rowGap: 1, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.HStack, { spacing: 1, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { w: "10px", h: "10px", bg: "gray.300", borderRadius: "sm" }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("span", { children: t('reportsWorkloadUnassigned') })] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.HStack, { spacing: 1, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { w: "10px", h: "10px", bg: "orange.300", borderRadius: "sm" }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("span", { children: t('reportsWorkloadAssignedNotCompleted') })] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.HStack, { spacing: 1, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { w: "10px", h: "10px", bg: "red.400", borderRadius: "sm" }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("span", { children: t('reportsWorkloadOverdue') })] }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.HStack, { spacing: 1, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { w: "10px", h: "10px", bg: "green.400", borderRadius: "sm" }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)("span", { children: t('reportsWorkloadCompleted') })] })] }));
    const grid = isLoading ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_WorkloadByDisciplineChartSkeleton__WEBPACK_IMPORTED_MODULE_7__.WorkloadByDisciplineChartSkeleton, {})) : rows.length === 0 ? ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.Text, { color: "gray.500", fontSize: "sm", children: t('noData') })) : ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.SimpleGrid, { templateColumns: {
            base: 'repeat(2, 1fr)',
            sm: 'repeat(3, 1fr)',
            md: 'repeat(4, 1fr)',
            lg: 'repeat(5, 1fr)',
        }, gap: 4, w: "100%", children: rows.map((row) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(WorkloadCard, { row: row, t: t }, row.disciplineId))) }));
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.Fragment, { children: [legend, (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { maxH: _lib_report_layout__WEBPACK_IMPORTED_MODULE_6__.REPORT_WIDGET_SCROLL_MAX_H, overflowY: "auto", pr: 3, sx: { scrollbarGutter: 'stable' }, children: grid })] }));
};


/***/ },

/***/ "./src/widgets/ddm-reports/ui/WorkloadByDisciplineChart/WorkloadByDisciplineChartSkeleton.tsx"
/*!****************************************************************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/WorkloadByDisciplineChart/WorkloadByDisciplineChartSkeleton.tsx ***!
  \****************************************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   WorkloadByDisciplineChartSkeleton: () => (/* binding */ WorkloadByDisciplineChartSkeleton)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/grid/simple-grid.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/skeleton/skeleton.mjs");
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/stack/h-stack.mjs");


function WorkloadByDisciplineChartSkeleton() {
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.SimpleGrid, { templateColumns: {
            base: 'repeat(2, 1fr)',
            sm: 'repeat(3, 1fr)',
            md: 'repeat(4, 1fr)',
            lg: 'repeat(5, 1fr)',
        }, gap: 4, children: Array.from({ length: 8 }).map((_, i) => ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_1__.Box, { borderWidth: "1px", borderRadius: "md", p: 3, bg: "gray.50", borderColor: "gray.200", children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Skeleton, { height: "14px", width: "80%", mb: 2 }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Skeleton, { height: "12px", width: "100%", borderRadius: "sm", mb: 2 }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_4__.HStack, { spacing: 3, children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Skeleton, { height: "14px", width: "24px" }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Skeleton, { height: "14px", width: "24px" }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Skeleton, { height: "14px", width: "24px" }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_3__.Skeleton, { height: "12px", width: "40px", ml: "auto" })] })] }, i))) }));
}


/***/ },

/***/ "./src/widgets/ddm-reports/ui/WorkloadByDisciplineChart/WorkloadByDisciplinePanel.tsx"
/*!********************************************************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/WorkloadByDisciplineChart/WorkloadByDisciplinePanel.tsx ***!
  \********************************************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   WorkloadByDisciplinePanel: () => (/* binding */ WorkloadByDisciplinePanel)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! react */ "./node_modules/react/index.js");
/* harmony import */ var react__WEBPACK_IMPORTED_MODULE_1___default = /*#__PURE__*/__webpack_require__.n(react__WEBPACK_IMPORTED_MODULE_1__);
/* harmony import */ var _chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/react */ "./node_modules/@chakra-ui/react/dist/esm/box/box.mjs");
/* harmony import */ var _entities_report__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @entities/report */ "./src/entities/report/index.ts");
/* harmony import */ var _shared_contexts_locale__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! @shared/contexts/locale */ "./src/shared/contexts/locale.tsx");
/* harmony import */ var _app_store_appStore__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! @app/store/appStore */ "./src/app/store/appStore.ts");
/* harmony import */ var _shared_ui__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! @shared/ui */ "./src/shared/ui/index.ts");
/* harmony import */ var _shared_lib_useDebounce__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! @shared/lib/useDebounce */ "./src/shared/lib/useDebounce.ts");
/* harmony import */ var _ReportsFilters__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! ../ReportsFilters */ "./src/widgets/ddm-reports/ui/ReportsFilters.tsx");
/* harmony import */ var _ReportPanelChrome__WEBPACK_IMPORTED_MODULE_9__ = __webpack_require__(/*! ../ReportPanelChrome */ "./src/widgets/ddm-reports/ui/ReportPanelChrome.tsx");
/* harmony import */ var _WorkloadByDisciplineChart__WEBPACK_IMPORTED_MODULE_10__ = __webpack_require__(/*! ./WorkloadByDisciplineChart */ "./src/widgets/ddm-reports/ui/WorkloadByDisciplineChart/WorkloadByDisciplineChart.tsx");











const DDM_DEBOUNCE_MS = 400;
const WorkloadByDisciplinePanel = () => {
    const t = (0,_shared_contexts_locale__WEBPACK_IMPORTED_MODULE_4__.useT)();
    const scope = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_5__.useAppStore)((s) => s.scope);
    const filters = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_5__.useAppStore)((s) => s.reportsUi.workloadFilters);
    const setWorkloadFilters = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_5__.useAppStore)((s) => s.setReportsWorkloadFilters);
    const page = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_5__.useAppStore)((s) => s.reportsUi.workload.page);
    const pageSize = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_5__.useAppStore)((s) => s.reportsUi.workload.pageSize);
    const setPagination = (0,_app_store_appStore__WEBPACK_IMPORTED_MODULE_5__.useAppStore)((s) => s.setReportsWorkloadPagination);
    const [ddmDraft, setDdmDraft] = (0,react__WEBPACK_IMPORTED_MODULE_1__.useState)('');
    (0,react__WEBPACK_IMPORTED_MODULE_1__.useEffect)(() => {
        if (scope?.ddmId != null)
            setDdmDraft(String(scope.ddmId));
        else
            setDdmDraft('');
    }, [scope?.ddmId]);
    const debouncedDdm = (0,_shared_lib_useDebounce__WEBPACK_IMPORTED_MODULE_7__.useDebounce)(ddmDraft, DDM_DEBOUNCE_MS);
    const ddmIdParsed = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => {
        const trimmed = debouncedDdm.trim();
        if (trimmed === '')
            return undefined;
        const n = Number(trimmed);
        return Number.isNaN(n) ? undefined : n;
    }, [debouncedDdm]);
    const filtersForQuery = (0,react__WEBPACK_IMPORTED_MODULE_1__.useMemo)(() => ({ ...filters, ddmId: ddmIdParsed }), [filters, ddmIdParsed]);
    (0,react__WEBPACK_IMPORTED_MODULE_1__.useEffect)(() => {
        const prev = _app_store_appStore__WEBPACK_IMPORTED_MODULE_5__.useAppStore.getState().reportsUi.workloadFilters;
        if (prev.ddmId === ddmIdParsed)
            return;
        setWorkloadFilters({ ...prev, ddmId: ddmIdParsed });
    }, [ddmIdParsed, setWorkloadFilters]);
    const query = (0,_entities_report__WEBPACK_IMPORTED_MODULE_3__.useWorkloadByDiscipline)(filtersForQuery, page, pageSize);
    return ((0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsxs)(_ReportPanelChrome__WEBPACK_IMPORTED_MODULE_9__.ReportPanelOuter, { children: [(0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_ReportPanelChrome__WEBPACK_IMPORTED_MODULE_9__.ReportPanelHeading, { title: t('reportsWorkload'), description: t('reportsWorkloadDescription') }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { mb: 4, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_ReportsFilters__WEBPACK_IMPORTED_MODULE_8__.ReportsFilters, { ddmInput: ddmDraft, onDdmInputChange: setDdmDraft }) }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_WorkloadByDisciplineChart__WEBPACK_IMPORTED_MODULE_10__.WorkloadByDisciplineChart, { data: query.data?.rows ?? [], isLoading: query.isLoading }), (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_chakra_ui_react__WEBPACK_IMPORTED_MODULE_2__.Box, { mt: 4, children: (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(_shared_ui__WEBPACK_IMPORTED_MODULE_6__.ListPagination, { currentPage: page, pageSize: pageSize, totalCount: query.data?.totalCount ?? 0, onPageChange: (nextPage) => setPagination({ page: nextPage }), onPageSizeChange: (size) => setPagination({ pageSize: size, page: 1 }) }) })] }));
};


/***/ },

/***/ "./src/widgets/ddm-reports/ui/WorkloadByDisciplineChart/index.ts"
/*!***********************************************************************!*\
  !*** ./src/widgets/ddm-reports/ui/WorkloadByDisciplineChart/index.ts ***!
  \***********************************************************************/
(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   WorkloadByDisciplineChart: () => (/* reexport safe */ _WorkloadByDisciplineChart__WEBPACK_IMPORTED_MODULE_0__.WorkloadByDisciplineChart),
/* harmony export */   WorkloadByDisciplineChartSkeleton: () => (/* reexport safe */ _WorkloadByDisciplineChartSkeleton__WEBPACK_IMPORTED_MODULE_1__.WorkloadByDisciplineChartSkeleton),
/* harmony export */   WorkloadByDisciplinePanel: () => (/* reexport safe */ _WorkloadByDisciplinePanel__WEBPACK_IMPORTED_MODULE_2__.WorkloadByDisciplinePanel)
/* harmony export */ });
/* harmony import */ var _WorkloadByDisciplineChart__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! ./WorkloadByDisciplineChart */ "./src/widgets/ddm-reports/ui/WorkloadByDisciplineChart/WorkloadByDisciplineChart.tsx");
/* harmony import */ var _WorkloadByDisciplineChartSkeleton__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! ./WorkloadByDisciplineChartSkeleton */ "./src/widgets/ddm-reports/ui/WorkloadByDisciplineChart/WorkloadByDisciplineChartSkeleton.tsx");
/* harmony import */ var _WorkloadByDisciplinePanel__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! ./WorkloadByDisciplinePanel */ "./src/widgets/ddm-reports/ui/WorkloadByDisciplineChart/WorkloadByDisciplinePanel.tsx");





/***/ },

/***/ "./node_modules/@chakra-ui/react/dist/esm/form-control/form-error.mjs"
/*!****************************************************************************!*\
  !*** ./node_modules/@chakra-ui/react/dist/esm/form-control/form-error.mjs ***!
  \****************************************************************************/
(__unused_webpack___webpack_module__, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   FormErrorIcon: () => (/* binding */ FormErrorIcon),
/* harmony export */   FormErrorMessage: () => (/* binding */ FormErrorMessage),
/* harmony export */   useFormErrorStyles: () => (/* binding */ useFormErrorStyles)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_styled_system__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/styled-system */ "./node_modules/@chakra-ui/styled-system/dist/esm/theming-props.mjs");
/* harmony import */ var _chakra_ui_utils__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/utils */ "./node_modules/@chakra-ui/utils/dist/esm/context.mjs");
/* harmony import */ var _chakra_ui_utils__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! @chakra-ui/utils */ "./node_modules/@chakra-ui/utils/dist/esm/cx.mjs");
/* harmony import */ var _form_control_mjs__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! ./form-control.mjs */ "./node_modules/@chakra-ui/react/dist/esm/form-control/form-control.mjs");
/* harmony import */ var _icon_icon_mjs__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! ../icon/icon.mjs */ "./node_modules/@chakra-ui/react/dist/esm/icon/icon.mjs");
/* harmony import */ var _system_forward_ref_mjs__WEBPACK_IMPORTED_MODULE_6__ = __webpack_require__(/*! ../system/forward-ref.mjs */ "./node_modules/@chakra-ui/react/dist/esm/system/forward-ref.mjs");
/* harmony import */ var _system_use_style_config_mjs__WEBPACK_IMPORTED_MODULE_7__ = __webpack_require__(/*! ../system/use-style-config.mjs */ "./node_modules/@chakra-ui/react/dist/esm/system/use-style-config.mjs");
/* harmony import */ var _system_factory_mjs__WEBPACK_IMPORTED_MODULE_8__ = __webpack_require__(/*! ../system/factory.mjs */ "./node_modules/@chakra-ui/react/dist/esm/system/factory.mjs");
'use client';









const [FormErrorStylesProvider, useFormErrorStyles] = (0,_chakra_ui_utils__WEBPACK_IMPORTED_MODULE_2__.createContext)({
  name: `FormErrorStylesContext`,
  errorMessage: `useFormErrorStyles returned is 'undefined'. Seems you forgot to wrap the components in "<FormError />" `
});
const FormErrorMessage = (0,_system_forward_ref_mjs__WEBPACK_IMPORTED_MODULE_6__.forwardRef)(
  (props, ref) => {
    const styles = (0,_system_use_style_config_mjs__WEBPACK_IMPORTED_MODULE_7__.useMultiStyleConfig)("FormError", props);
    const ownProps = (0,_chakra_ui_styled_system__WEBPACK_IMPORTED_MODULE_1__.omitThemingProps)(props);
    const field = (0,_form_control_mjs__WEBPACK_IMPORTED_MODULE_4__.useFormControlContext)();
    if (!field?.isInvalid)
      return null;
    return /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(FormErrorStylesProvider, { value: styles, children: /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(
      _system_factory_mjs__WEBPACK_IMPORTED_MODULE_8__.chakra.div,
      {
        ...field?.getErrorMessageProps(ownProps, ref),
        className: (0,_chakra_ui_utils__WEBPACK_IMPORTED_MODULE_3__.cx)("chakra-form__error-message", props.className),
        __css: {
          display: "flex",
          alignItems: "center",
          ...styles.text
        }
      }
    ) });
  }
);
FormErrorMessage.displayName = "FormErrorMessage";
const FormErrorIcon = (0,_system_forward_ref_mjs__WEBPACK_IMPORTED_MODULE_6__.forwardRef)((props, ref) => {
  const styles = useFormErrorStyles();
  const field = (0,_form_control_mjs__WEBPACK_IMPORTED_MODULE_4__.useFormControlContext)();
  if (!field?.isInvalid)
    return null;
  const _className = (0,_chakra_ui_utils__WEBPACK_IMPORTED_MODULE_3__.cx)("chakra-form__error-icon", props.className);
  return /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(
    _icon_icon_mjs__WEBPACK_IMPORTED_MODULE_5__.Icon,
    {
      ref,
      "aria-hidden": true,
      ...props,
      __css: styles.icon,
      className: _className,
      children: /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(
        "path",
        {
          fill: "currentColor",
          d: "M11.983,0a12.206,12.206,0,0,0-8.51,3.653A11.8,11.8,0,0,0,0,12.207,11.779,11.779,0,0,0,11.8,24h.214A12.111,12.111,0,0,0,24,11.791h0A11.766,11.766,0,0,0,11.983,0ZM10.5,16.542a1.476,1.476,0,0,1,1.449-1.53h.027a1.527,1.527,0,0,1,1.523,1.47,1.475,1.475,0,0,1-1.449,1.53h-.027A1.529,1.529,0,0,1,10.5,16.542ZM11,12.5v-6a1,1,0,0,1,2,0v6a1,1,0,1,1-2,0Z"
        }
      )
    }
  );
});
FormErrorIcon.displayName = "FormErrorIcon";




/***/ },

/***/ "./node_modules/@chakra-ui/react/dist/esm/link/link.mjs"
/*!**************************************************************!*\
  !*** ./node_modules/@chakra-ui/react/dist/esm/link/link.mjs ***!
  \**************************************************************/
(__unused_webpack___webpack_module__, __webpack_exports__, __webpack_require__) {

__webpack_require__.r(__webpack_exports__);
/* harmony export */ __webpack_require__.d(__webpack_exports__, {
/* harmony export */   Link: () => (/* binding */ Link)
/* harmony export */ });
/* harmony import */ var react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! react/jsx-runtime */ "./node_modules/react/jsx-runtime.js");
/* harmony import */ var _chakra_ui_styled_system__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! @chakra-ui/styled-system */ "./node_modules/@chakra-ui/styled-system/dist/esm/theming-props.mjs");
/* harmony import */ var _chakra_ui_utils__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! @chakra-ui/utils */ "./node_modules/@chakra-ui/utils/dist/esm/cx.mjs");
/* harmony import */ var _system_forward_ref_mjs__WEBPACK_IMPORTED_MODULE_3__ = __webpack_require__(/*! ../system/forward-ref.mjs */ "./node_modules/@chakra-ui/react/dist/esm/system/forward-ref.mjs");
/* harmony import */ var _system_use_style_config_mjs__WEBPACK_IMPORTED_MODULE_4__ = __webpack_require__(/*! ../system/use-style-config.mjs */ "./node_modules/@chakra-ui/react/dist/esm/system/use-style-config.mjs");
/* harmony import */ var _system_factory_mjs__WEBPACK_IMPORTED_MODULE_5__ = __webpack_require__(/*! ../system/factory.mjs */ "./node_modules/@chakra-ui/react/dist/esm/system/factory.mjs");
'use client';







const Link = (0,_system_forward_ref_mjs__WEBPACK_IMPORTED_MODULE_3__.forwardRef)(function Link2(props, ref) {
  const styles = (0,_system_use_style_config_mjs__WEBPACK_IMPORTED_MODULE_4__.useStyleConfig)("Link", props);
  const { className, isExternal, ...rest } = (0,_chakra_ui_styled_system__WEBPACK_IMPORTED_MODULE_1__.omitThemingProps)(props);
  return /* @__PURE__ */ (0,react_jsx_runtime__WEBPACK_IMPORTED_MODULE_0__.jsx)(
    _system_factory_mjs__WEBPACK_IMPORTED_MODULE_5__.chakra.a,
    {
      target: isExternal ? "_blank" : void 0,
      rel: isExternal ? "noopener" : void 0,
      ref,
      className: (0,_chakra_ui_utils__WEBPACK_IMPORTED_MODULE_2__.cx)("chakra-link", className),
      ...rest,
      __css: styles
    }
  );
});
Link.displayName = "Link";




/***/ }

}]);
//# sourceMappingURL=ddm-reports.js.map