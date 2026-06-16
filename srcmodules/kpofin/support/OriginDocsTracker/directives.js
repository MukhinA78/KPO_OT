angular.module("Directives", ["ng"])
.directive('maincontent', function ($window) {
	return function (scope, element) {
		var w = angular.element($window);
		scope.getWindowDimensions = function() {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch(scope.getWindowDimensions, function (newValue, oldValue) {
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.style = () => {
				return {
					'width': '100%',
					'height': (newValue.h - 270)
				};
			};
			scope.styleFilters = () => {
				return {
					'width': newValue.w - 50,
					'height': 70
				};
			};
			scope.styleTable = () => {
				scope.tableHeight = (newValue.h - 270)// - 140
				return {
					'width': newValue.w - 50,
					'height': scope.tableHeight - 30
				};
			};
			scope.styleFooter = () => {
				return {
					'width': newValue.w - 50,
					'height': 30,
					'padding-top':5
				};
			};
		}, true);
		w.bind('resize', () => scope.$apply());
		w.bind("load", (e) => scope.$apply());
	};
})
.directive("confirmDialog", ["$compile", "$timeout", ($compile, $timeout) => {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			isuser:"=",
			headerText:"@", 
			headerSrc:"@",
			saveSrc:"@",
			imgPrefix:"@",
			eHeight:"@",
			eWidth:"@",
			messageScope:"=",
			directiveScope:"="
		},
		templateUrl :	"../img/kpofin/OriginDocsTracker/confirmDialog.html",
		
		link: (scope, element, attrs, controller) => {
			scope.directiveScope = scope;
			scope.tr = {delDoc: "Delete"};
			scope.Documents = [];
			scope.earlyDocuments = [];
			scope.typesModel = {'fieldValue':'ID', 'fieldName':'Type'};
			scope.init = function() {
				scope.addIcon = "data:image/png;base64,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";
				scope.delIcon = "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB4AAAAeCAYAAAA7MK6iAAAABGdBTUEAALGPC/xhBQAAACBjSFJNAAB6JgAAgIQAAPoAAACA6AAAdTAAAOpgAAA6mAAAF3CculE8AAAABmJLR0QA/wD/AP+gvaeTAAAAB3RJTUUH4wUZBQwO9DP0CQAABQxJREFUSMe1l2tsVEUUx/9n5m7b7RbWFtsKlnZpfWxNEGh5Q9OCG1HjNxMNmghaExMDQlADGjEkJqbGBEMRjCiRYEKJwS98EERquqgFBJqSiC1GytKKlC10+9reu/d1/NDutrvd7bYGTzK5yZyZ85v/zJ05M+Tz1QgAhJRGsCNDUHu6bFeOiwdDPciv2apkzalQQATtZot5u3G3dSEwyCX5M6msvFyIDCfSGJPPVyNTgW1dxc3m85Z305eKq7RqrsjIqQTJBSDyEOAebdbPzDfAVquth1vC15o62/e/bj64YpmcZACpwcP/XLULnq6TrrLqClKyNhBoHQjFACkpYplgdDH4JJva4fA1/6Xgie1W9hyvmBqYGTca/daSPW2FIuu+zSRELUCFCf2SLsk4f5Bt+ytbC9Vf3PJYsPiJagmK08YiMeCVRr+1dN91r3TmHiIhd4xAOQmEUkABgApIiB3SmXdo6f6At6PRbyXGiAO3nfZba/dd9wpH9kGQWDfi59igxr6M5KrH+0gw6CnNoIOPftjqHTztt5KC+y802dV72gqFw7kbRCviYeMVJipN9l8SmBmaGoGmRlYIxbl71q7zBWZbkx1tIUtLPcLWw+Re9pLILluznUhsBIjiocnWN3V9FKqq2mgVlZHM1JEh/Ri8DgjHiOKfzlyw8lZuriASr45BE9Wkmt400KiDqDbj8dcW32n6zQIA6ZmTK8qrnpfOeTU7iMSa+OA0CSzRlxIa9eeAhJGVZ53iwQATAHpx75/zZKb7FIjK0ilK7ksHjbW9xvrgulsfLO4QHzGzcLgqQSiZCEqcXk5SpgoFACohxVnhZWbxJgCQWDByIsVPKzNg2WmKxQiHNYTDGiybY4WTr5ACkgueBKC8sOEdJXf12xPUMjNyswXm5ikJh068GYYJTZMAZ4+LwAj06Lg7aCXrW9KwfouiOEtWK2MHPo11ZWDlQ5l4rjI71ehjkEQTRPjm514cOxcCTSCTWzywRInKofGhpmI8xXYpOkPROptNZ9Gy/kQoEdD8VwRdvVbczmZmaJoO0zAnHVSgR0+iFgC43+4+ZyrHv64zXz7QHUhsQ0QIDdu4G9bj6lVVg6ZGwDy5YkGU6t8IPHv0M1OpAwC2LwPCjM+1DCJAjq5EdMvoWgSCRqdk+maArctnAYj3iMg2hlvA6EzQHPtOfZ+mM+5kU21pJyK5tmqRNAe6B5yeqoeJaMn0jsHpcvmo0brvW2c+QYhMN74/Um/C0g8DfPv/UQoA6IZtHO459oUJR85IWvQU5QtjKHjLWbzcTUSrAaJ7DGWwvVe/fOBIdj6LWFoUGS70HP/EstW+ejD/cI+hAPNJjvTVG7/usaGMnHCxG4h7cY3wbykPsqlt01TtrHavoOBmWOq23l3Lg4q3JsaLu3OV+6rl72942ocHemuZ+SQAe9qcMbPBfAKGWnv3/YVXc3zVcrwz4ZZJuN9XLft2LmrnSGgj2KoDOPgfoLfBVh1HQq+Edkah8ftelpZ6Ep4wBEepR+gXPw/TzOIzlDPbTyQNEGYBNGPiYGNmAhwAcwMs7V2z65eGyI+bhjLnV8hkF4hJnzBsaFAvnbNmrP9UkUWrisnhqhjN3R6A3AAY4H6Ab4DtVjbCLebfzV1DDVtNZ+VySY6slAtP6R9tAOth6H+02gWr5nJ3Uwe5nnlLisKFCphh37lidn33sVk0vwhG3wDJ2Y8IypiBdFnuX/sHoxWqKjK7AAAAJXRFWHRkYXRlOmNyZWF0ZQAyMDE5LTA1LTI1VDA1OjEyOjE0LTA0OjAw/XcxTQAAACV0RVh0ZGF0ZTptb2RpZnkAMjAxOS0wNS0yNVQwNToxMjoxNC0wNDowMIwqifEAAAAASUVORK5CYII=";
				scope.Documents = [{
					ID:0,
					Type:null,
					changed:false
				}];
				scope.earlyDocuments = scope.$parent.item.Documents != null ? scope.$parent.item.Documents.split(', ') : [];
				scope.headerText = "Documents for " + scope.$parent.item.PostingYear + " : " + scope.$parent.item.FI + " - " + scope.$parent.item.Name;
				if (scope.headerText.length > 60) {
					scope.headerText = scope.headerText.slice(0, 60) + '...';
				}
				scope.$apply();
			};
			scope.getOriginTrackerTypes = function(query) {
				return Promise.resolve($.ajax({
					type: "POST",
					url	: g_vars.urlPrefix,
					data: {
						"func"	:	"kpofin.getOrignTrackerTypes",
						"query" : 	query
					}
				}))
				.then((res) => {
					if (res.ok) {
						return res.data;
					} else {
						return null;
					}
				});
			};
			scope.searchCallback = function(key, query) {
				
				var row = _.find(scope.Documents, {"$$hashKey":key});
				if (row) {
					
					return scope.getOriginTrackerTypes(query)
					.then((data) => {
						return data;
					})
					.finally(()=> setTimeout(() => scope.$apply()))
				} else {
					throw new Error("Permission row is undefined.");
				}
			};
			scope.modalBlockContent = function(eHeight, eWidth){
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
						
			scope.addDocument = function() {
				scope.Documents.push({
					ID:0,
					Type:null,
					changeable:true
				});
			};
			
			scope.delDocument = function(key) {
				var row = _.find(scope.Documents, {"$$hashKey": key});
				if (row) {
					
					_.remove(scope.Documents, function(a) {
						return a.$$hashKey == key;
					})
				}
			};
			
			scope.initiateWF = function(direction) {
				
				scope.$parent.modalScope.loading("Please, wait.");
				var doc, docs = scope.Documents;
				
				var earlyDoc, earlyDocs = scope.$parent.item.Documents;
				if (!!earlyDocs){
					earlyDocs = earlyDocs.split(', ');
					
					for (doc of docs) {
						if (!!!doc.Type) {
							scope.$parent.modalScope.alert("Error", "One or more types of Documents wasn't chosen.","error");
							return;
						}
						for (earlyDoc of earlyDocs) {
							if(doc.Type == earlyDoc){
								scope.$parent.modalScope.alert("Error", "WF for type of cocuments(" + earlyDoc + ") was initiated early. ", "error");
								return;
							}
						}
					}
				} else {
					for (doc of docs) {
						if (!!!doc.Type) {
							scope.$parent.modalScope.alert("Error", "One or more types of Documents wasn't chosen.","error");
							return;
						}
					}
				}
				
				return Promise.resolve($.ajax({
					type: "POST",
					url: g_vars.urlPrefix,
					data:{
						"func":"kpofin.initiateTrackerWF",
						"nodeID":scope.$parent.item.DataID,
						"FI":scope.$parent.item.FI,
						"PostingYear":scope.$parent.item.PostingYear,
						"direction":direction,
						"documents":JSON.stringify(docs)
					}
				}))
				.then((res) => {
					if (res.ok) {
						scope.$parent.modalScope.alert("Message", "WF successfuly initiated.", "message");
						$("#InvTablePanelID").jsGrid("loadData");
						scope.closeWindow();
						return null;
					} else {
						throw new Error(res.errMsg);
					}
				})
				.caught((err) => scope.$parent.modalScope.alert("Error", err.message, "error"))
				.finally(() => setTimeout(() => scope.$apply()))
			};
			
			scope.show = function() {
				scope.init();
				$("#" + scope.id).css({"filter" : "alpha(opacity=80)"}).fadeIn(1);
				return new Promise(function(resolve, reject) {
						var dialog	= document.getElementById(scope.id);
						dialog.addEventListener('click', function handleButtonClicks(e) {
							if (e.target.tagName !== 'IMG' && e.target.tagName !== 'img') {return;}
							if (e.target.id === scope.id.toString() + '_close') {
								
								dialog.removeEventListener('click', handleButtonClicks);
								scope.closeWindow();
								resolve(false);
								return;
							}
							if (e.target.id === scope.id.toString() + '_save') {
								
								scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);
								return scope.saveAliaces()
								.then((res) => {
									var ret = {
										ok:true,
										data:res.data
									};
									dialog.removeEventListener('click', handleButtonClicks);
									scope.$parent.modalScope.close();
									scope.closeWindow();
									resolve(ret);
								})	
								.caught((err) => scope.$parent.modalScope.alert("Error", err.message, "error"))
							}
						})
					})
				
				.caught((err) => scope.$parent.modalScope.alert("Error", err.message, "error"))
				.finally(() => setTimeout(() => scope.$apply()))
			};
			
			scope.closeWindow = function() {
				scope.error = null;
				scope.newRuleName = "";
				scope.newTemplateDescription = "";
				angular.element("#" + scope.id).css({"filter" : "alpha(opacity=80)"}).fadeOut(1);
			}
			angular.element(document).ready(() => {
				$("#" + scope.id + "_content").draggable({handle:".popup_block_header_text"});
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
} ]);