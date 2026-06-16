angular.module("Logs", ["ng"])

.directive("detailedLogDialog", ["$compile", "$timeout", function ($compile, $timeout) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			headerText:"@", 
			headerSrc:"@",
			saveSrc:"@",
			imgPrefix:"@",
			eHeight:"@",
			eWidth:"@",
			messageScope:"=",
			directiveScope:"="
		},
		templateUrl: "../img/kponotifications/main/directiveTemplates/detailedLogDialog.html",
		link: function (scope, element, attrs, controller) {
			scope.directiveScope = scope;
			scope.tr = {delAliace: scope.$parent.gv.translates.delAliace};
			scope.categoryCache = {};
			scope.pageData = [];
			scope.agent = null;
			scope.agents = [{"ID":null,"Name":"-- select agent --"},
							{"ID":9025,"Name":"Send agent"},
							{"ID":9026,"Name":"Write to queue agent"}];
			
			scope.init = function() {
				scope.availableCategories = scope.$parent.availableCategories;
				scope.delConditionIcon = scope.$parent.model.icons.delConditionIcon;
				scope.addConditionIcon = scope.$parent.model.icons.addConditionIcon;
				//
				$("#DateSelector").datepicker({
					dateFormat: 'yy-mm-dd',
					timeFormat: 'hh:mm',
					changeYear: true,
					changeMonth: true,
					showButtonPanel: true,
					onSelect: function(dateText, inst) {
						scope.date = dateText;
					},
					onChangeMonthYear: function(dateText, inst) {
						scope.date = $("#DateSelector").val();
					}
				});
			};
			
			scope.doFiltering = function() {
				scope.currentPage = 1;
				scope.rebuldCurrentPage()
			};
			
			scope.clearFiltering = function() {
				scope.date = undefined;
				scope.status = undefined;
				scope.agent = null;
				scope.firstPage();
			};
			
			scope.modalBlockContent = function(eHeight, eWidth) {
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			
			scope.modalPageContent = function(eHeight, eWidth) {
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			
			scope.rebuldCurrentPage = function() {
				return scope.getPageData(scope.currentPage, 20, scope.date, scope.status, scope.agent)
				.then(function(sum) {
					scope.pageData = sum;
					return true;
				})
				.finally(function() {
					setTimeout(function() { scope.$apply(); });
				})	
			};
			
			scope.prevPage = function(){
				if(scope.currentPage > 1){
					scope.currentPage = scope.currentPage - 1;
					scope.rebuldCurrentPage()
				}
			};
			
			scope.nextPage = function(){
				if(scope.currentPage < scope.pageCount){
					scope.currentPage = scope.currentPage + 1;
					scope.rebuldCurrentPage()
				}
			};
			
			scope.firstPage = function(){
				if(scope.currentPage != 1){
					scope.currentPage = 1;
					scope.rebuldCurrentPage()
				}
			};
			
			scope.lastPage = function(){
				if(scope.currentPage != scope.pageCount){
					scope.currentPage = scope.pageCount;
					scope.rebuldCurrentPage()
				}
			};
			
			scope.getPageData = function(currentPage, countRecordOnPage, date, status, agent) {
				scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);
				return scope.$parent.model.getLogPageData(currentPage, countRecordOnPage, date, status, agent)
				.then(function(data) {
					scope.countRecords = data.totalCount;
					scope.currentPage = data.currentPage;
					scope.pageCount = data.pageCount;
					scope.pageOfStr = data.currentPage + "/" + data.pageCount;
					scope.$parent.modalScope.close();
					return data.rowData
				})
				.caught(function(err) {
					scope.$parent.modalScope.alert("Error", err.message, "error");
				})
			};
			
			scope.clearLog = function() {
				scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);
				return scope.$parent.model.clearDetailedLog()
				.then(function(res) {
					scope.$parent.modalScope.close();
					scope.pageData = [];
					scope.clearFiltering();
				})
				.caught(function(err) {
					scope.$parent.modalScope.alert("Error", err.message, "error");
				})
				.finally(function() {
					setTimeout(function() { scope.$apply(); });
				})
			};
			
			scope.show = function() {
				scope.init();
				return scope.getPageData(1, 20)
				.then(function(sum) {
					scope.pageData = sum;
					setTimeout(function() { scope.$apply(); });
					$("#" + scope.id).css({ "filter" : "alpha(opacity=80)" }).fadeIn(1);
					return new Promise(function(resolve, reject) {
						
						var dialog	= document.getElementById(scope.id);
						dialog.addEventListener('click', function handleButtonClicks(e) {
							if (e.target.tagName !== 'IMG' && e.target.tagName !== 'img') { return; }
							if (e.target.id === scope.id.toString() + '_close') {
								dialog.removeEventListener('click', handleButtonClicks);
								scope.closeWindow();
								resolve(false);
							}
							if (e.target.id === scope.id.toString() + '_save') {
								scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);
								return scope.saveAliaces()
								.then(function(res) {
									var ret = {
										ok:true
									};
									dialog.removeEventListener('click', handleButtonClicks);
									scope.$parent.modalScope.close();
									scope.closeWindow();
									resolve(ret);
								})	
								.caught(function(err) {
									scope.$parent.modalScope.alert("Error", err.message, "error");
								})
							}
						})
					})
				})
				.caught(function(err) {
					scope.$parent.modalScope.alert("Error", err.message, "error");
				})	
				.finally(function() {
					setTimeout(function() { scope.$apply(); });
				})
			};
			
			scope.closeWindow = function() {
				scope.error = null;
				scope.newRuleName = "";
				scope.newTemplateDescription = "";
				angular.element("#" + scope.id).css({ "filter" : "alpha(opacity=80)" }).fadeOut(1);
			}
			angular.element(document).ready(function() {
				$("#" + scope.id + "_content").draggable({ handle:".popup_block_header_text" });
				scope.marginTop	=	-1 * scope.eHeight/2;
				scope.marginLeft=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
 } ])