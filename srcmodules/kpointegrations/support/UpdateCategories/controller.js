var app = angular.module('updateCategoriesApp', ['MavAngularDirectives']);
app.factory('Controller', ['$http', function($scope) {
	function Controller(data) {
		if (data) {
			this.setData(data);
		}
		var element = document.querySelector('[ng-controller="mainCtrl"]');
		this.appScope = angular.element(element).scope();
	};
	Controller.prototype = {
		setData : (data) => {
			
			Controller.prototype['appScope'] = data;
		},
		
		getLogData: (currentPage, countRecordOnPage, status) => {
			
			return Promise.resolve($.ajax({
				type: "GET",
				url: Controller.prototype['appScope'].gv.urlPrefix + "/api/v2/kpointegration/UpdateCategoriesLog",
				headers: {
					OTCSticket: decodeURIComponent($.cookie('LLCookie'))
				},
				data:{
					currentPage: currentPage,
					countRecordOnPage: countRecordOnPage,
					status: status
				}
			}))
			.then(function(res) {
				
				if(res.results.ok) {
					
					return res.results
				} else {
					
					throw new Error(res.results.errMsg);
				}
			})
		},
		
		saveState : (type, withCallBacks, attrsData, sql) => {
					
			return Promise.resolve($.ajax({
				type: "POST",
				url: Controller.prototype['appScope'].gv.urlPrefix,
				data: {
					"func"	:	"kpointegration.SavePreviewState",
					"type"	:	type,
					"withCallBacks"	:	withCallBacks,
					"attrsData"	:	attrsData,
					"sql"	:	sql
				}
			}))
			.then(function(res) {
				
				if (!res.ok) {
					throw new Error(res.errMsg);
				}
				
				return Promise.resolve(true);
			})
		},
		
		getPreviewState : () => {
					
			return Promise.resolve($.ajax({
				type: "POST",
				url: Controller.prototype['appScope'].gv.urlPrefix,
				data: {
					"func"	:	"kpointegration.GetPreviewState"
				}
			}))
			.then(function(res) {
				
				if (!res.ok) {
					throw new Error(res.errMsg);
				}
				
				return Promise.resolve(res);
			})
		},
		
		getHarvesterAdminToken : () => {
			
			return Promise.resolve($.ajax({
				type: "POST",
				url: Controller.prototype['appScope'].gv.urlPrefix,
				data: {
					"func"	:	"kpointegration.GetHarvesterToken",
					'ClientID'	:	"HarvesterSystemAdmin"
				}
			}))
			.then(function(res) {
				
				if (!res.ok) {
					throw new Error(res.errMsg);
				}
				
				return Promise.resolve(res.data.authorization);
			})
		},
		
		refresh : (parentID, subType, sqlCodeData) => {
			
			return Promise.resolve($.ajax({
				type: "POST",
				url: Controller.prototype['appScope'].gv.urlPrefix,
				data: {
					'func'	:	"kpointegration.GetDataForUpdateCategories",
					'Query'	:	sqlCodeData,
					'parentID'	:	parentID,
					'SubType'	:	subType,
					'RangeCount':	20
				}
			}))
			.then(function(res) {
				
				return Promise.resolve(res);
			})
		},
		
		clearBuffer : () => {
			
			return Promise.resolve($.ajax({
				type: "POST",
				url: Controller.prototype['appScope'].gv.urlPrefix,
				data: {
					'func'	:	"kpointegration.clearUpdatedCategoryLog"
				}
			}))
			.then(function(res) {
				
				return Promise.resolve(res);
			})
		},
		
		updateMapCell : (data, type, withCallBacks, attrsData) => {
			
			return Promise.resolve($.ajax({
				type: "POST",
				url: Controller.prototype['appScope'].gv.urlPrefix,
				data: {
					"func"	:	"kpointegration.UpdateCategoriesProcess",
					'data'	:	data,
					'type'	:	type,
					'withCallBacks' : withCallBacks,
					'attrsData': attrsData
				}
			}))
			.then(function(res) {
				
				return Promise.resolve(res);
			})
		},
		
		startUpdateProcess : (sqlBase64, attributes, actionType, withCallBacks, totalCount, queueDescription, harvesterURL, token) => {
			
			return Promise.resolve($.ajax({
				type: "POST",
				url: `${harvesterURL}/opentext/api/upgrade/categories`,
				beforeSend: function(xhr) {
					xhr.setRequestHeader("Authorization", `${token}`);
				},
				dataType: "json",
				type: "POST",
				data: {
					sqlBase64: sqlBase64,
					attributes: JSON.stringify(attributes),
					actionType: actionType,
					withCallBacks: withCallBacks,
					totalCount: totalCount,
					queueDescription: queueDescription
				}
			}))
			.then(function(res) {
				
				return Promise.resolve(res);
			})
		}
	};
	return Controller;
}])