angular.module("Directives", ["ng"])
.directive('ngIf', function() {
	return {
		link: function(scope, element, attrs) {
			if (scope.$eval(attrs.ngIf)) {
				// remove '<div ng-if...></div>'
				//element.replaceWith(element.children())
			} else {
				element.replaceWith('');
			}
		}
	}
})
.directive('maincontent', function ($window) {
	return function (scope, element) {
		scope.otFooterHeight = 200;
		var w = angular.element($window);
		scope.getWindowDimensions = function () {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch(scope.getWindowDimensions, function (newValue, oldValue) {
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.bottomBlockHeight = 90;
			
			scope.styleShow = function () {
				return {
					'display': 'block'
				};
			};
			scope.styleHide = function () {
				return {
					'display': 'none'
				};
			};
			scope.style = function () {
				return {
					'width': (newValue.w - 5),
					'max-height': (newValue.h - scope.otFooterHeight + 5),
					'overflow-x': 'hidden',
					'overflow-y': 'auto'
				};
			};
			
			scope.leftPanel = function () {
				return {
					'overflow-x': 'hidden',
					'overflow-y': 'auto',
					'min-height':100,
					'height': (newValue.h - scope.otFooterHeight - 60 - 60)
				};
			};
			
			scope.rightPanel = function () {
				return {
					'overflow-x': 'hidden',
					'overflow-y': 'auto',
					'min-height':100,
					'min-width':scope.otFooterHeight,
					height:scope.windowHeight - scope.otFooterHeight - 25 - 58,
					'width': (newValue.w - ($("#templatesGrid").width() + $("#usersGrid").width() + 40)),
				};
			};
			
			scope.panelContainer = function () {
				return {
					'display': 'flex',
					'display': '-ms-flexbox',
					'overflow-x':'auto',
					'flex-direction': 'row',
					'border': '1px solid silver',
					'height':scope.windowHeight - scope.otFooterHeight - 60,
					/* avoid browser level touch actions */
					'xtouch-action': 'none' 
				};
			};
			
			scope.bottomBlock = function () {
				var rpanel = $('#panel-right'),
					rpH = rpanel.height();
				return {
					'overflow-y':'hidden',
					'overflow-x':'hidden',
					'min-height':'40px',
					'padding':'0px 0px 0px 0px',
					'height':scope.bottomBlockHeight,
					'width': (newValue.w - ($("#templatesGrid").width() + $("#usersGrid").width() + 40)),
				};
			};
			
			scope.bottomBlockContent = function () {
				var needH = scope.bottomBlockHeight - 30;
				return {
					'overflow-y':'auto',
					'overflow-x':'hidden',
					'min-height':'40px',
					'padding':'0px 0px 0px 0px',
					'height':needH,
					'width': (newValue.w - ($("#templatesGrid").width() + $("#usersGrid").width() + 40)),
				};
			};
			scope.rightsBlock_1 = function () {
				var rpanel = $('#panel-right'),
					rpH = rpanel.height();
				var	needH = Math.ceil((scope.windowHeight - scope.otFooterHeight - scope.bottomBlockHeight)/2); 
				return {
					'overflow-y':'hidden',
					'overflow-x':'hidden',
					'min-height':'40px', 
					'padding':'0px 0px 0px 0px',
					'height':needH - 20 - 7 - 30, 
					'width': (newValue.w - ($("#templatesGrid").width() + $("#usersGrid").width() + 40)),
				};
			};
			scope.rightsBlock_2 = function () {
				var rpanel = $('#panel-right'),
					rpH = rpanel.height();
				var	needH = Math.ceil((scope.windowHeight - scope.otFooterHeight - scope.bottomBlockHeight)/2); 
				return {
					'overflow-y':'auto',
					'overflow-x':'hidden',
					'min-height':'40px', 
					'padding':'0px 0px 0px 0px',
					'height':needH - 20 - 7 - 30, 
					'width': (newValue.w - ($("#templatesGrid").width() + $("#usersGrid").width() + 40)),
				};
			};
			scope.rightsBlocks = function () {
				var rpanel = $('#panel-right'),
					rpH = rpanel.height();
				var	needH = Math.ceil((scope.windowHeight - scope.otFooterHeight - scope.bottomBlockHeight)/2); 
				return {
					'overflow-y':'hidden',
					'overflow-x':'hidden',
					'min-height':'40px', 
					'padding':'0px 0px 0px 0px',
					'height':needH - 20 - 7, 
					'width': (newValue.w - ($("#templatesGrid").width() + $("#usersGrid").width() + 40)),
				};
			};
			scope.rightsBlocksHsContent = function () { 
				var rpanel = $('#panel-right');
				return {
					'overflow-y':'hidden',
					'overflow-x':'auto',
					'padding':'0px 0px 0px 0px',
					'width': rpanel.width() - 10
				};
			};
			scope.rightsBlocksContent = function () { 
				var rpanel = $('#panel-right'),
					rpH = rpanel.height();
				var	needH = Math.ceil((scope.windowHeight - scope.otFooterHeight - scope.bottomBlockHeight)/2) - 30;
				return {
					'overflow-y':'auto',
					'overflow-x':'auto',
					'min-height':'40px',
					'padding':'0px 0px 0px 0px',
					'height':'calc(100% - 30px)',
					'width': (newValue.w - ($("#templatesGrid").width() + $("#usersGrid").width() + 40)),
				};
			};
			scope.rightsBlocksContent_2 = function () { 
				var rpanel = $('#panel-right'),
					rpH = rpanel.height();
				var	needH = Math.ceil((scope.windowHeight - scope.otFooterHeight - scope.bottomBlockHeight)/2) - 30;
				return {
					'overflow-y':'auto',
					'overflow-x':'auto',
					'min-height':'40px',
					'padding':'0px 0px 0px 0px',
					'height':'calc(100% - 30px)',
					'width': (newValue.w - ($("#templatesGrid").width() + $("#usersGrid").width() + 40)),
				};
			};
		}, true);		
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e) { 
			scope.$apply();
		});
	};
})

.directive("liveSearchSelect", ["$compile", "$timeout", function ($compile, $timeout) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			width: '=?',
			blur: '&ngBlur',
			ngModel: '=?',
			blocked: '=',
			nameId: '@',
			itemTemplate: '@',
			liveSearchWaitTimeout: '=?',
			recordFieldName: '@',
			recordFieldValue: '@',
			recordFieldImg: '@',
			data: '=?',
			placeholder: "@"
		},
		require: 'ngModel',
		templateUrl:	"../img/kponotifications/main/directiveTemplates/liveSearchSelect.html",
		link: function (scope, element, attrs, controller) {
			var timeout;
			if (scope.data && scope.data.length > 0) {
				var obj = {};
				obj[ scope.recordFieldValue ] = scope.ngModel;
				var row = _.find(scope.data, obj);
				if (row) {
					scope.id = row[ scope.recordFieldValue ];
					scope.name = row[ scope.recordFieldName ];
					scope.selectedImg = row[ scope.recordFieldImg ];
				}
			}
			scope.results = scope.data;
			scope.visible = false;
			scope.selectedIndex = -1;
			scope.selectedChanged = 0;
			scope.tagScope = scope;
			
			scope.select = function (index) {
				scope.selectedIndex = index;
				scope.visible = false;
			};
			
			var elementName = element.find('input')[1],
				elementId = element.find('input')[0];
			
			scope.isSelected = function (index) {
				return (scope.selectedIndex === index);
			};
			
			scope.$watch("selectedChanged", function(newValue, oldValue) {
				var item = scope.results[scope.selectedIndex];
				
				if (item) {
					var name = item[scope.recordFieldName];
					var val = item[scope.recordFieldValue];
					var img = item[scope.recordFieldImg];
					scope.selectedImg = img;
					angular.element(elementName).val(name);
					angular.element(elementId).val(val);
					scope.ngModel = val;
					angular.element(elementId).focusout();
				}
			});
			
			scope.$watch("visible", function(newValue, oldValue) {
				
				if (newValue === false) {
					return;
				}
				var offset = getPosition(element[0]);
				var top = offset.y + element[0].clientHeight + 1;
				var left = offset.x;
				scope.top = top + 'px';
				scope.left = left + 'px';
				scope.oldtop = top;
				scope.oldleft = left;
			});
			
			setInterval(function() {  
				var offset = getPosition(element[0]);
				var top = offset.y + element[0].clientHeight + 1;
				var left = offset.x;
				var posChenged = false;
				if (scope.oldtop != top) {
					scope.top = offset.y + element[0].clientHeight + 1 + 'px';
					scope.oldtop = top;
					posChenged = true;
				}
				if (scope.oldleft != left) {
					scope.left = offset.x + 'px';
					posChenged = true;
				}
				if (posChenged) {
					scope.$apply();
				}
			}, 50);
			
			elementName.onblur = function (e) {
				setTimeout(function() {
					// if was't click on popup list.
					scope.visible = false;
					scope.selectedChanged++;
					scope.$apply();
					return;
				}, 300);
			};
			
			scope.collapse = function(){
				
				elementName.focus();
			};
			
			elementName.onfocus = function (e) {
				
				var target = angular.element(elementName);
				$timeout(function () {
					scope.results = scope.data;
					scope.visible = true;
					scope.selectedIndex = -1;
					scope.results = scope.results.filter(function(elem, pos) {
						return scope.results.indexOf(elem) == pos;
					});
				}, scope.liveSearchWaitTimeout || 50);
			};
			
			var getPosition = function (element) {
				var xPosition = 20;
				var yPosition = 0;
				var initialElement = element;
				
				while (element && element != document.body/*!element.classList.contains("modal-dialog")*/) {
					xPosition += element.offsetLeft - element.scrollLeft + element.clientLeft;
					yPosition += element.offsetTop - element.scrollTop + element.clientTop;
					element = element.offsetParent;
				}
				element = initialElement
				while (element && element != document.body/*!element.classList.contains("modal-dialog")*/) {
					yPosition -= element.scrollTop;
					element = element.parentElement;
				}
				return { x: xPosition, y: yPosition };
			};
			function getInternetExplorerVersion() {
				// Returns the version of Internet Explorer or a -1
				// (indicating the use of another browser).
				var isChrome = !!window.chrome && !!window.chrome.webstore;
				if (isChrome) {
					return -1;
				} else {
					// Opera 8.0+
					var isOpera = (!!window.opr && !!window.opr.addons) || !!window.opera || navigator.userAgent.indexOf(' OPR/') >= 0;
					// Firefox 1.0+
					var isFirefox = typeof InstallTrigger !== 'undefined';
					// Safari 3.0+ "[object HTMLElementConstructor]" 
					var isSafari = Object.prototype.toString.call(window.HTMLElement).indexOf('Constructor') > 0 || (function (p) { return p.toString() === "[object SafariRemoteNotification]"; })(!window['safari'] || window['safari'].pushNotification);
					// Internet Explorer 6-11
					var isIE = /*@cc_on!@*/false || !!document.documentMode;
					// Edge 20+
					var isEdge = !isIE && !!window.StyleMedia;
					// Chrome 1+
					var isChrome = !!window.chrome && !!window.chrome.webstore;
					// Blink engine detection
					var isBlink = (isChrome || isOpera) && !!window.CSS;
					return 1;
				}
				return rv;
			};
			var itemTemplate = element.attr("item-template") || "{{result}}";
			var template =	"<div ng-show='visible'>" +
							"<ul " +
								"ng-style=\"{'top':top,'left':left,'width':width, 'max-height':250, 'overflow-x': 'hidden', 'overflow-y': 'auto'}\" " +
								"class='searchresultspopup'> " +
									"<li	ng-class=\"{ 'selected' : isSelected($index) }\" " +
									"		ng-click='select($index)' " +
									"		ng-repeat='result in results'>" + itemTemplate + " " +
									"</li>" +
							"</ul>" +
							"</div>";
			var searchPopup = $compile(template)(scope);
			setTimeout(function(){
				
				/** FIND THE PARENT MODAL TO APPEND TO, OTHERWISE APPEND TO BODY **/
				var parentElement = /*document.getElementsByClassName("mCont")[0] ||*/ document.body;
				parentElement.appendChild(searchPopup[0]);
			})
		}
	};
} ])

.directive("editExclusionListDialog", ["$compile", "$timeout", function ($compile, $timeout) {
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
			newRuleName:"@",
			newTemplateDescription:"@",
			emailTemplates: "=",
			modalScope:"=",
			directiveScope:"="
		},
		templateUrl:	"../img/kponotifications/main/directiveTemplates/editExclusionList.html",
		link: function (scope, element, attrs, controller) {
			scope.directiveScope = scope;
			scope.gv = scope.$parent.gv;
			scope.exclusionUsers = [];
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			scope.modalBlockContent = function(eHeight, eWidth){
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			scope.addNewExclusionUser = function() {
				return scope.$parent.model.selectUser(600, 400, scope, 1)
				.then(function(data) {
					if (data.value) {
						// Merge Exclusion user
						return scope.$parent.model.updateExclusionUsersForRule(scope.ruleID, data.value)
						.then(function(res){
							if (res.ok){
								scope.modalScope.alert("", "Exclusion List Successfully Updated.", "message")
								.then(function() {
									return scope.init()
								})
							} else {
								throw new Error(res.errMsg);
							}
						})
					}
				})
				.caught(function(err) {
					scope.modalScope.alert("",err.message,"error");
				})
				.finally(function() {
					setTimeout(function() { scope.$apply(); });
				})
			};
			scope.editExclusionList = function(data) {
				scope.ruleID = data.id;
				return scope.init()
				.then(function() {
					
					$("#" + scope.id).css({ "filter" : "alpha(opacity=80)" }).fadeIn(1);
					return new Promise(function(resolve, reject) {
						var dialog	= document.getElementById(scope.id);
						dialog.addEventListener('click', function handleButtonClicks(e) {
							if (e.target.tagName !== 'IMG' && e.target.tagName !== 'img') { return; }
							if (e.target.id === scope.id.toString() + '_close') {
								dialog.removeEventListener('click', handleButtonClicks);
								scope.closeWindow();
								resolve(false);
								return;
							}
						})
					})
				})
				.caught(function(err) {
					scope.modalScope.alert("",err.message,"error");
				})
				.finally(function() {
					setTimeout(function() { scope.$apply(); });
				})
			};
			scope.deleteFromList = function(key) {
				var row = _.find(scope.exclusionUsers, { "$$hashKey": key });
				if (row) {
					scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);
					return scope.$parent.model.deleteUserFromExclusionList(scope.ruleID, row.UserID)
					.then(function() {
						return scope.modalScope.alert("","User successfully deleted.","message")
						.then(function() {
							return scope.init()
						})
					})
					.caught(function(err) {
						scope.modalScope.alert("",err.message,"error");
					})
					.finally(function() {
						setTimeout(function() { scope.$apply(); });
					})
				}
			};
			scope.closeWindow = function() {
				angular.element("#" + scope.id).css({ "filter" : "alpha(opacity=80)" }).fadeOut(1);
			};
			scope.init = function() {
				scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);
				return scope.$parent.model.getExclusionUsersForRule(scope.ruleID)
				.then(function(data) {
					scope.exclusionUsers = data;
				})
				.finally(function() {
					scope.$parent.modalScope.close();
					setTimeout(function() { scope.$apply(); });
				})
			}
			angular.element(document).ready(function() {
				$("#" + scope.id + "_content").draggable({ handle:".popup_block_header_text" });
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
} ])
.directive("addNewRuleDialog", ["$compile", "$timeout", function ($compile, $timeout) {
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
			newRuleName:"@",
			newTemplateDescription:"@",
			emailTemplates: "=",
			messageScope:"=",
			directiveScope:"="
		},
		templateUrl:	"../img/kponotifications/main/directiveTemplates/addNewRuleDialog.html",
		link: function (scope, element, attrs, controller) {
			scope.directiveScope = scope;
			scope.gv = scope.$parent.gv;
			scope.newRuleType = 1;
			scope.newRuleMapID = null;
			scope.ruleTypes = [
				{"value":1, "name":"Nodes"},
				{"value":2, "name":"Workflows"},
				{"value":3, "name":"Forms"},
				{"value":4, "name":"Custom job"}, //SJ-simple job
				{"value":5, "name":"Custom job from SQL"}
			];
			scope.existsWFMaps = scope.gv.existsWFMaps;
			scope.isEdit = false;
			scope.aliaces = [];
			scope.addIcon = scope.$parent.model.icons.addConditionIcon;
			scope.delIcon = scope.$parent.model.icons.delConditionIcon;
			
			scope.getEmptySheduleModel = function(){
				return {
					DMask: scope.$parent.model.makeMask(7, 1),
					HMask: scope.$parent.model.makeMask(24, 1),
					MMask: scope.$parent.model.makeMask(12, 1)
				}
			};
			scope.scheduleModel = scope.getEmptySheduleModel();
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			scope.modalBlockContent = function(eHeight, eWidth){
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			scope.addAliace = function(){
				scope.aliaces.push({"ID":null});
				setTimeout(function() { scope.$apply(); scope.$parent.$apply(); });
			};
			scope.delAliace = function(id) {
				_.remove(scope.aliaces, function(a) {
					return a.ID == id;
				});
				setTimeout(function() { scope.$apply(); scope.$parent.$apply(); });
			};
			scope.cahngeSingleSend = function(v) {
				scope.newSingleSend = (v) ? 1 : 0;
				if (scope.isEdit) {
					scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);
					scope.$parent.model.cahngeSingleSend(scope.$parent.selectedRuleRow.id, scope.newSingleSend)
					.then(function(data) {
						scope.$parent.modalScope.close();
						return true
					})
					.caught(function(err) {
						scope.messageScope.alert("",err.message,"error");
					})
					.finally(function() {
						setTimeout(function() { scope.$apply(); });
					})
				}
			};
			scope.changeMap = function(newRuleMapID){
				scope.newRuleMapID = newRuleMapID;
			};
			scope.updateRuleType = function(newRuleType){
				scope.newRuleType = newRuleType;
			};
			scope.newRule = function() {
				
				scope.allAliaces = scope.$parent.aliaces;
				scope.scheduleModel = scope.getEmptySheduleModel();
				scope.isEdit = false;
				scope.headerText = scope.$parent.gv.translates.createNewRule;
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
							var ok = true, errMsg = '';
							if (!scope.newRuleName){
								scope.messageScope.alert("",scope.$parent.gv.translates.nameIsNotFill,"error");
								return;
							};
							if (!scope.newTemplateDescription){
								scope.messageScope.alert("",scope.$parent.gv.translates.descriptionIsNotFill,"error");
								return;
							};
							dialog.removeEventListener('click', handleButtonClicks);
							var i, aliaces = [];
							for(i = 0; i < scope.aliaces.length; i++){
								if (aliaces.indexOf(scope.aliaces[i].ID) == -1  && scope.aliaces[i].ID) {
									 aliaces.push(scope.aliaces[i].ID);
								}
							}
							var ret = { 
								description		:	scope.newTemplateDescription,
								name			:	scope.newRuleName,
								type			:	scope.newRuleType,
								mapID			:	scope.newRuleMapID,
								singleSend		:	scope.newSingleSend,
								isActive		:	scope.newIsActive,
								isUnsubscrible			:	scope.newIsUnsubscrible,
								EnableSend				:	scope.newSendingEnable,
								messageTemplate			:	scope.newMessageTemplate,
								unsubscribleTemplate	:	scope.newUnsubscribleTemplate,
								fieldFrom		:	scope.fieldFrom,
								repeatInterval	:	scope.repeatInterval, 
								isRecipientsNull:	scope.isRecipientsNull,
								aliaces			:	'[' + aliaces.toString() + ']',
								DayMask : scope.$parent.model.crackMask(scope.scheduleModel.DMask).mask,
								HourMask : scope.$parent.model.crackMask(scope.scheduleModel.HMask).mask,
								MinuteMask : scope.$parent.model.crackMask(scope.scheduleModel.MMask).mask,
								additionalParameters: scope.additionalParameters
							};
							scope.closeWindow();
							resolve(ret);
						}
					})
				})
			};
			scope.editRule = function(data) {
				scope.allAliaces = scope.$parent.aliaces;
				scope.isEdit = true;
				scope.headerText = scope.$parent.gv.translates.editNewRule;
				scope.newRuleName = data.name;
				scope.newRuleType = data.type;
				scope.newRuleMapID = data.mapID;
				scope.newTemplateDescription = data.description;
				scope.newSingleSend = data.singleSend;
				scope.newIsActive = data.isActive;
				scope.newIsUnsubscrible = data.isUnsubscrible
				scope.newSendingEnable = data.EnableSend;
				scope.newMessageTemplate = data.messageSend;
				scope.newUnsubscribleTemplate = data.unsubscribleTemplate;
				scope.fieldFrom = data.fieldFrom;
				scope.repeatInterval = scope.repeatInterval;
				scope.isRecipientsNull = data.isRecipientsNull;
				scope.repeatInterval = data.repeatInterval;
				scope.additionalParameters = data.additionalParameters;
				// Set default masks value
				scope.scheduleModel.DMask = scope.$parent.model.makeMask(7, data.DayMask);
				scope.scheduleModel.HMask = scope.$parent.model.makeMask(24, data.HourMask);
				scope.scheduleModel.MMask = scope.$parent.model.makeMask(12, data.MinuteMask);
				
				scope.aliaces = [];
				if (data.aliaces){
					var i, aliaces = JSON.parse(data.aliaces);
					for(i = 0; i<aliaces.length; i++){
						if (aliaces[i]) {
							scope.aliaces.push({"ID":aliaces[i]})
						}
					}
				}
				$("#" + scope.id).css({ "filter" : "alpha(opacity=80)" }).fadeIn(1);
				return new Promise(function(resolve, reject) {
					var dialog	= document.getElementById(scope.id);
					dialog.addEventListener('click', function handleButtonClicks(e) {
						if (e.target.tagName !== 'IMG' && e.target.tagName !== 'img') { return; }
						if (e.target.id === scope.id.toString() + '_close') {
							dialog.removeEventListener('click', handleButtonClicks);
							scope.closeWindow();
							resolve(false);
							return;
						}
						if (e.target.id === scope.id.toString() + '_save') {
							var ok = true, errMsg = '';
							
							if (!scope.newRuleName){
								scope.messageScope.alert("",scope.$parent.gv.translates.nameIsNotFill,"error");
								return;
							};
							if (!scope.newTemplateDescription){
								scope.messageScope.alert("",scope.$parent.gv.translates.descriptionIsNotFill,"error");
								return;
							};
							dialog.removeEventListener('click', handleButtonClicks);
							var i, aliaces = [];
							for(i = 0; i < scope.aliaces.length; i++){
								if (aliaces.indexOf(scope.aliaces[i].ID) == -1 && scope.aliaces[i].ID) {
									 aliaces.push(scope.aliaces[i].ID);
								}
							}
							var ret = {
								id				:	data.id,
								description		:	scope.newTemplateDescription, 
								name			:	scope.newRuleName,
								type			:	scope.newRuleType,
								mapID			:	scope.newRuleMapID,
								singleSend		:	scope.newSingleSend, 
								isActive		:	scope.newIsActive,
								isUnsubscrible	:	scope.newIsUnsubscrible,
								EnableSend		:	scope.newSendingEnable,
								messageTemplate	:	scope.newMessageTemplate,
								unsubscribleTemplate	:	scope.newUnsubscribleTemplate,
								fieldFrom		:	scope.fieldFrom,
								repeatInterval	:	scope.repeatInterval,
								isRecipientsNull:	scope.isRecipientsNull,
								aliaces			:	'[' + aliaces.toString() + ']',
								DayMask : scope.$parent.model.crackMask(scope.scheduleModel.DMask).mask,
								HourMask : scope.$parent.model.crackMask(scope.scheduleModel.HMask).mask,
								MinuteMask : scope.$parent.model.crackMask(scope.scheduleModel.MMask).mask,
								additionalParameters: scope.additionalParameters
							};
							scope.closeWindow();
							scope.isEdit = false;
							resolve(ret);
						}
					})
				})
			};
			scope.updateAdditionalParameters = function(val) {
				scope.additionalParameters =  val;
			};
			scope.closeWindow = function() {
				scope.error = null;
				scope.newRuleName = "";
				scope.newRuleType = 1;
				scope.newRuleMapID = null;
				scope.newTemplateDescription = "";
				scope.newMessageTemplate = null;
				scope.newUnsubscribleTemplate = null;
				scope.newSingleSend = null;
				scope.newIsActive = null;
				scope.newIsUnsubscrible = null;
				scope.newSendingEnable = null;
				scope.fieldFrom = null;
				scope.repeatInterval = null;
				scope.isRecipientsNull = null;
				scope.aliaces = [];
				angular.element("#" + scope.id).css({ "filter" : "alpha(opacity=80)" }).fadeOut(1);
			}
			angular.element(document).ready(function() {
				$("#" + scope.id + "_content").draggable({ handle:".popup_block_header_text" });
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
 } ])
 .directive("attrinuteMappingDialog", ["$compile", "$timeout", function ($compile, $timeout) {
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
		templateUrl:	"../img/kponotifications/main/directiveTemplates/attrinuteMappingDialog.html",
		link: function (scope, element, attrs, controller) {
			scope.directiveScope = scope;
			scope.gv = scope.$parent.gv;
			scope.existsWFMaps = scope.gv.existsWFMaps;
			scope.tr = {delAliace: scope.$parent.gv.translates.delAliace};
			scope.categoryCache = {};
			scope.wfMapCache = {};
			scope.attrsAliaces = [];
			scope.init = function() {
				scope.availableAliacesTypes = scope.$parent.availableAliacesTypes;
				scope.availableCategories = scope.$parent.availableCategories;
				scope.delConditionIcon = scope.$parent.model.icons.delConditionIcon;
				scope.addConditionIcon = scope.$parent.model.icons.addConditionIcon;
				scope.availableAliacesServices = scope.$parent.availableAliacesServices;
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
			scope.saveAliaces = function() {
				if (scope.attrsAliaces.length > 0){
					var i, item, saveBuf = [];
					for(i=0; i<scope.attrsAliaces.length; i++) {
						item = scope.attrsAliaces[i];
						if (	(item.CatID && item. AttrID && item.NickName && item.changed) ||
							(item.ServiceID && item.NickName && item.changed) ||
							(item.MapID && item. AttrID && item.NickName && item.changed)
						) {
							if ((item.ServiceID && item.NickName && item.changed)) {
								delete  item.CatID;
								delete  item.AttrID;
								delete  item.MapID;
							} else {
								if (item.CatID && item. AttrID && item.NickName && item.changed) {
									delete  item.ServiceID;
									delete  item.MapID;
								} else {
									delete  item.ServiceID;
									delete  item.CatID;
								}
							}
							saveBuf.push(item)
						}
					}
					if (saveBuf.length > 0) {
						return Promise.map(saveBuf, function(aliace) {
							return scope.$parent.model.saveAliaceRow(aliace)
							.then(function(res) {
								return res
							})
						}) 
						.then(function(res) {
							res.data = scope.attrsAliaces;
							return res
						})
						.caught(function(err) {
							return  new Promise(function(done, reject) {
								throw new Error(err.message);
							})
						})
					} else {
						return  new Promise(function(done, reject) {
							throw new Error("No data to save.");
						});
					}
				} else {
					return  new Promise(function(done, reject) {
						throw new Error("No data to save.");
					});
				}
			};
			scope.changeMap = function(key) {
				var row = _.find(scope.attrsAliaces, { "$$hashKey": key });
				if (row) {
					if (row.MapID) {
						scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);
						if (!scope.wfMapCache[ row.MapID.toString() ]) {
							return scope.$parent.model.getWFAttributes(row.MapID)
							.then(function(res) {
								if (!res.ok) {
									throw new Error(res.errMsg);
								}
								row.aliasWFAttributes = res.data;
								scope.$parent.modalScope.close();
							})
							.caught(function(err) {
								scope.$parent.modalScope.alert("Error", err.message, "error");
							})
							.finally(function() {
								setTimeout(function() { scope.$apply(); });
							})
						} else {
							row.aliasWFAttributes = scope.wfMapCache[ row.MapID.toString() ];
							setTimeout(function() { scope.$apply(); });
							scope.$parent.modalScope.close();
						}
					}
					row.changed = true;
				}
				setTimeout(function() { scope.$apply(); });
			};
			
			scope.changeWFAttribute = function(key) {
				var row = _.find(scope.attrsAliaces, { "$$hashKey": key });
				if (row) {
					var attrRow = _.find(row.aliasWFAttributes, { "ID": row.AttrID });
					if (attrRow) {
						row.AttrType = attrRow.Type;
					}
					row.changed = true;
				}
				setTimeout(function() { scope.$apply(); });
			};
			
			scope.changeAttribute = function(key) {
				var row = _.find(scope.attrsAliaces, { "$$hashKey": key });
				if (row) {
					var attrRow = _.find(row.aliasAttributes, { "ID": row.AttrID });
					if (attrRow) {
						row.AttrType = attrRow.Type;
					}
					row.changed = true;
				}
				setTimeout(function() { scope.$apply(); });
			};
			
			scope.changeAliace = function(key) {
				var row = _.find(scope.attrsAliaces, { "$$hashKey": key });
				if (row) {
					row.changed = true;
				}
				setTimeout(function() { scope.$apply(); });
			};
			
			scope.changeAliaceType = function(key) {
				var row = _.find(scope.attrsAliaces, { "$$hashKey": key });
				if (row) {
					row.changed = true;
					row.CatID = null;
					row.AttrID = null;
					row.ServiceID = null;
				}
				setTimeout(function() { scope.$apply(); });
			};
			
			scope.changeCategory = function(key) {
				var row = _.find(scope.attrsAliaces, { "$$hashKey": key });
				if (row) {
					row.changed = true;
					if (!scope.categoryCache[ row.CatID.toString() ]) {
						scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);
						return scope.$parent.model.getAttrsOfCategories(row.CatID) 
						.then(function(res) {
							scope.categoryCache[ row.CatID.toString() ] = res.value;
							row.aliasAttributes = res.value;
							scope.$parent.modalScope.close();
						})
						.caught(function(err) {
							scope.$parent.modalScope.alert("Error", err.message, "error");
						})
						.finally(function() {
							setTimeout(function() { scope.$apply(); });
						})
					} else {
						row.aliasAttributes = scope.categoryCache[ row.CatID.toString() ];
					}
				}
			};
			
			scope.addAliace = function() {
				scope.attrsAliaces.unshift({
					ID:0,
					CatID:null,
					MapID:null,
					AttrID:null,
					NickName:null,
					changed:false
				});
			};
			
			scope.delAliace = function(key) {
				var row = _.find(scope.attrsAliaces, { "$$hashKey": key });
				if (row) {
					scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);
					scope.$parent.model.delAliace(row.ID)
					.then(function(res) {
						 _.remove(scope.attrsAliaces, function(a) {
						  return a.$$hashKey == key;
						});
						return scope.rebuldCurrentPage()
						.then(function(res) {
							scope.$parent.aliaces = scope.attrsAliaces; 
							scope.$parent.modalScope.close();
						})
					})
					.caught(function(err) {
						scope.$parent.modalScope.alert("Error", err.message, "error");
					})
					.finally(function() {
						setTimeout(function() { scope.$apply(); });
					})
				}
			};
			
			scope.rebuldCurrentPage = function() {
				return scope.getAllAttrsAliaces(scope.currentPage, 20)
				.then(function(sum) {
					scope.attrsAliaces = sum;
					return true;
				})
				.finally(function() {
					setTimeout(function() { scope.$apply(); });
				})	
			};
			
			scope.prevPage = function() {
				if (scope.currentPage > 1){
					scope.currentPage = scope.currentPage - 1;
					scope.rebuldCurrentPage()
				}
			};
			
			scope.nextPage = function() {
				if (scope.currentPage < scope.pageCount){
					scope.currentPage = scope.currentPage + 1;
					scope.rebuldCurrentPage()
				}
			};
			
			scope.firstPage = function() {
				if (scope.currentPage != 1){
					scope.currentPage = 1;
					scope.rebuldCurrentPage()
				}
			};
			
			scope.lastPage = function() {
				if (scope.currentPage != scope.pageCount){
					scope.currentPage = scope.pageCount;
					scope.rebuldCurrentPage()
				}
			};
			
			scope.getAllAttrsAliaces = function(currentPage, countRecordOnPage) {
				return scope.$parent.model.getAllAttrsAliaces(currentPage, countRecordOnPage)
				.then(function(data) {
					scope.countRecords = data.totalCount;
					scope.currentPage = data.currentPage;
					scope.pageCount = data.pageCount;
					scope.pageOfStr = data.currentPage + "/" + data.pageCount;
					scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);
					
					return Promise.map(data.rowData, function(d) {
						d['aliasAttributes'] = [];
						d['aliasWFAttributes'] = [];
						switch (d.AliaceType){
							case 'attribute':
								if (!scope.categoryCache[ d.CatID.toString() ]) {
									return scope.$parent.model.getAttrsOfCategories(d.CatID) 
									.then(function(res) {
										scope.categoryCache[ d.CatID.toString() ] = res.value;
										d.aliasAttributes = res.value;
										return d;
									})
								} else {
									d.aliasAttributes = scope.categoryCache[ d.CatID.toString() ];
									return d;
								}
							break;
							case 'wfattribute':
								if (!scope.wfMapCache[ d.MapID.toString() ]) {
									return scope.$parent.model.getWFAttributes(d.MapID)
									.then(function(res) {
										scope.wfMapCache[ d.MapID.toString() ] = res.data;
										d.aliasWFAttributes = res.data;
										return d;
									})
								} else {
									d.aliasWFAttributes = scope.wfMapCache[ d.MapID.toString() ];
									return d;
								}
							break;
							default:
								d.ServiceID = parseInt(d.ServiceID);
								return d;
							break;
						}
					})
					.then(function(sum) {
						scope.$parent.modalScope.close();
						return sum
					})
				})
			};
			
			scope.show = function() {
				scope.init();
				return scope.getAllAttrsAliaces(1, 20)
				.then(function(sum) {
					
					scope.attrsAliaces = sum;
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
								return;
							}
							if (e.target.id === scope.id.toString() + '_save') {
								
								scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);
								return scope.saveAliaces()
								.then(function(res) {
									var ret = {
										ok:true,
										data:res.data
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
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
 } ])