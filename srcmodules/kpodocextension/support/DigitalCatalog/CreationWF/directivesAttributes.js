angular.module("DirectivesAttributes", ["ng"])

.directive("category", ["$compile", "$timeout", function ($compile, $timeout) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel:'=?',
			extModel:'=?',
			prefix:'=?',
			imgPrefix:'=?',
			modalScope:'=?',
			changeValueCallBack:'&',
			appModel:'=?',
			editTextDialog:'=?',
			appScope:'=?',
			readonly:'=?',
			dirty:'='
		},
		require: 'ngModel',
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/category.html",
		link: function (scope, element, attrs, controller) {
			scope.imgPrefix = gv.imgPrefix;
			scope.insertAt = function (array, index, ...elementsArray) {
				array.splice(index, 0, ...elementsArray);
			};
			scope.setOtherExtensionOrder = function(_i) {
				let i = 0;
				if(scope.ngModel.length > 0) {
					for(i = 0; i < scope.ngModel.length; i++) {
						for(j = 0; j < scope.extModel.length; j++) {
							if(scope.extModel[j].Definition.AfterAttrID.toString() == scope.ngModel[ i ].ID.toString()) {
								
								scope.insertAt(scope.ngModel, _i + 1, scope.extModel[ j ]);
								scope.extModel.splice(j, 1);
								scope.setOtherExtensionOrder(_i + 1);
							} else if(( scope.extModel[ j ].Definition.AfterAttrID == null) && 
								i == scope.ngModel.length - 1) {
								
								scope.insertAt(scope.ngModel, _i + 1, scope.extModel[ j ]);
								scope.extModel.splice(j, 1);
								scope.setOtherExtensionOrder(_i + 1);
							}
						}
					}
				} else {
					/*
					for(j = 0; j < scope.extModel.length; j++) {
						
						scope.insertAt(scope.ngModel, _i + j + 1, scope.extModel[ j ]);
						scope.extModel.splice(j, 1);
						scope.setOtherExtensionOrder(_i + j + 1);
					}
					*/
					scope.ngModel = scope.extModel;
					$timeout(() => scope.$apply(), 10);
				}
			};
			scope.$watch("ngModel", function(newValue, oldValue) {
				
				_.forEach(scope.extModel, function(attr) {
					attr.isHidden = false;
					attr.isExtension = 1;
					attr.ID = attr.AttributeID;
					attr.DisplayName = attr.Definition.AttributeName
				});
				_.forEach(scope.ngModel, function(attr) {
					if(attr.isExtension !== 1) {
						// See stupid but it's valid if category without attrs but with extension
						attr.isExtension = 0;
					}
				});
				let i = 0, j = 0;
				if(scope.ngModel && scope.ngModel.length > 0) {
					for(i = 0; i < scope.ngModel.length; i++) {
						if(scope.extModel && scope.extModel.length > 0) {
						for(j = 0; j < scope.extModel.length; j++) {
							
							if(scope.extModel[j].Definition.AfterAttrID == scope.ngModel[ i ].ID) {
								
								scope.insertAt(scope.ngModel, i + 1, scope.extModel[j]);
								scope.extModel.splice(j, 1);
								scope.setOtherExtensionOrder(i + 1);
							} else if(( scope.extModel[j].Definition.AfterAttrID == null) && 
								i == scope.ngModel.length - 1) {
								
								scope.insertAt(scope.ngModel, j + 1, scope.extModel[ j ]);
								scope.extModel.splice(j, 1);
								scope.setOtherExtensionOrder(j + 1);
							}
						}
						}
					}
				} else {
					/*
					for(j = 0; j < scope.extModel.length; j++) {
						
						scope.insertAt(scope.ngModel, j + 1, scope.extModel[ j ]);
						scope.extModel.splice(j, 1);
						scope.setOtherExtensionOrder(j + 1);
					}*/
					scope.ngModel = scope.extModel;
					$timeout(() => scope.$apply(), 10);
				}
			})
		}
	}
} ])
.directive("attributeField", ["$compile", "$timeout", function ($compile, $timeout) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel:'=?',
			prefix:'=?',
			imgPrefix:'=?',
			modalScope:'=?',
			changeValueCallBack:'&',
			appScope:'=?',
			appModel:'=?',
			readonly:'=?',
			dirty:'='
		},
		require: 'ngModel',
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/attributeField.html",
		link: function (scope, element, attrs, controller) {
			//scope.changeValueCallBack.bind();
		}
	}
} ])
.directive("dateField", ["$compile", "$timeout", function ($compile, $timeout) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel:'=?',
			prefix:'=?',
			imgPrefix:'=?',
			modalScope:'=?',
			changeValueCallBack:'&',
			appScope:'=?',
			appModel:'=?',
			readonly:'=?',
			dirty:'='
		},
		require: 'ngModel',
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/dateFieldAttr.html",
		link: function (scope, element, attrs, controller) {
			scope.prefix = (scope.prefix) ? scope.prefix : '';
			scope.imgPrefix = gv.imgPrefix;
			if(scope.appScope && scope.appScope.allAttrs) {
				let o;
				for(o of Object.keys(scope.appScope.allAttrs)) {
					let b = o.split(',');
					let oCatID = parseInt(b[0].slice(1, b[0].length)); 
					if(oCatID == scope.ngModel.categoryKey[0]){
						let i;
						for(i of scope.appScope.allAttrs[ o ].Children) {
							if(i.ID == scope.ngModel.ID && !i.instance) {
								i.instance = scope;
							} 
						}
					}
				}
			}
			scope.$watch(function() {}, function (value) {
				//Code you want to be run after rendering changes 
				scope.valueElement = element.find('input')[0];
				if(scope.ngModel.values[ 0 ]) {
					
					scope.displayValue = moment(scope.ngModel.values[ 0 ]).format("Y-MM-DD HH:mm:ss");
					scope.ngModel.values = [ moment(scope.ngModel.values[ 0 ]).format("Y-MM-DDTHH:mm:ss") ];
				}
				 
				//D/2023/10/11:0:0:0
				$(scope.valueElement).datetimepicker({
					step: 15,
					format: 'Y-m-d H:i:s',
					formatTime: 'H:i:s',
					formatDate: 'Y-m-d',
					timepicker:true,
					weeks:false,
					defaultDate: (scope.ngModel.values[0])?scope.ngModel.values[0]:null,
					defaultTime: (scope.ngModel.values[0])?(scope.ngModel.values[0]).split("T")[1]:null,
					onChangeDateTime:function () {
						
						scope.displayValue = moment(this.getValue()).format("Y-MM-DD HH:mm:ss");
						scope.ngModel.values = [ moment(this.getValue()).format("Y-MM-DDTHH:mm:ss") ];
						scope.appScope.$broadcast('changeAttributeValue', scope.ngModel);
						if(scope.changeValueCallBack) {
							scope.changeValueCallBack.call();
						}
						scope.appScope.dirty = true;
						$timeout(() => scope.$apply(), 10);
					}
				});
			})
			
			scope.deleteValue = function(){
				scope.appScope.dirty = true;
				scope.ngModel.values = [];
				scope.displayValue = null;
				$("#" + scope.prefix + "_Attr_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]).val('');
				$timeout(() => scope.$apply(), 10);
			}
		}
	}
} ])
.directive("booleanField", ["$compile", "$timeout", function ($compile, $timeout) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel:'=?',
			prefix:'=?',
			imgPrefix:'=?',
			modalScope:'=?',
			appScope:'=?',
			changeValueCallBack:'&',
			appModel:'=?',
			readonly:'=?',
			dirty:'='
		},
		require: 'ngModel',
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/booleanFieldAttr.html",
		link: function (scope, element, attrs, controller) {
			
			scope.prefix = (scope.prefix) ? scope.prefix : '';
			if(scope.appScope && scope.appScope.allAttrs) {
				let o;
				for(o of Object.keys(scope.appScope.allAttrs)) {
					let b = o.split(',');
					let oCatID = parseInt(b[0].slice(1, b[0].length)); 
					if(oCatID == scope.ngModel.categoryKey[0]){
						let i;
						for(i of scope.appScope.allAttrs[ o ].Children) {
							if(i.ID == scope.ngModel.ID && !i.instance) {
								i.instance = scope;
							} 
						}
					}
				}
			}
			scope.deleteValue = function(){
				scope.appScope.dirty = true;
				scope.ngModel.values = [];
				scope.displayValue = null;
				$("#Attr_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]).val('');
				$timeout(() => scope.$apply(), 10);
			}
			scope.changeValue = function(){
				scope.appScope.dirty = true;
				scope.appScope.$broadcast('changeAttributeValue', scope.ngModel);
				if(scope.changeValueCallBack) {
					scope.changeValueCallBack.call();
				}
				$timeout(() => scope.$apply(), 10);
			}
		}
	}
} ])
.directive("textField", ["$compile", "$timeout", function ($compile, $timeout) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel:'=?',
			prefix:'=?',
			imgPrefix:'=?',
			modalScope:'=?',
			appScope:'=?',
			changeValueCallBack:'&',
			appModel:'=?',
			readonly:'=?',
			dirty:'='
		},
		require: 'ngModel',
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/textFieldAttr.html",
		link: function (scope, element, attrs, controller) {
			
			scope.prefix = (scope.prefix) ? scope.prefix : '';
			if(scope.appScope && scope.appScope.allAttrs) {
				let o;
				for(o of Object.keys(scope.appScope.allAttrs)) {
					let b = o.split(',');
					let oCatID = parseInt(b[0].slice(1, b[0].length)); 
					if(oCatID == scope.ngModel.categoryKey[0]){
						let i;
						for(i of scope.appScope.allAttrs[ o ].Children) {
							if(i.ID == scope.ngModel.ID && !i.instance) {
								i.instance = scope;
							} 
						}
					}
				}
			}
			scope.deleteValue = function(){
				scope.appScope.dirty = true;
				scope.ngModel.values = [];
				scope.displayValue = null;
				$("#Attr_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]).val('');
				$timeout(() => scope.$apply(), 10);
			}
			scope.changeValue = function(){
				scope.appScope.dirty = true;
				scope.appScope.$broadcast('changeAttributeValue', scope.ngModel);
				if(scope.changeValueCallBack) {
					scope.changeValueCallBack.call();
				}
				$timeout(() => scope.$apply(), 10);
			}
		}
	}
} ])
.directive("textPopupField", ["$compile", "$timeout", function ($compile, $timeout) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel:'=?',
			prefix:'=?',
			imgPrefix:'=?',
			modalScope:'=?',
			appScope:'=?',
			changeValueCallBack:'&',
			appModel:'=?',
			readonly:'=?',
			dirty:'='
		},
		require: 'ngModel',
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/textPopupFieldAttr.html",
		link: function (scope, element, attrs, controller) {
			
			scope.popupTemplate = "../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/textFieldPopUp.html";
			scope.prefix = (scope.prefix) ? scope.prefix : '';
			scope.$watch(function() {}, function (value) {
				//Code you want to be run after rendering changes 
				scope.valueElement = element.find('input')[0]; 
				scope.valueElement.onfocus = scope.onFocus;
				scope.valueElement.onblur = scope.onBlur;
			});
			
			if(scope.appScope && scope.appScope.allAttrs) {
				let o;
				for(o of Object.keys(scope.appScope.allAttrs)) {
					let b = o.split(',');
					let oCatID = parseInt(b[0].slice(1, b[0].length)); 
					if(oCatID == scope.ngModel.categoryKey[0]){
						let i;
						for(i of scope.appScope.allAttrs[ o ].Children) {
							if(i.ID == scope.ngModel.ID && !i.instance) {
								i.instance = scope;
							} 
						}
					}
				}
			}
			scope.deleteValue = function(){
				scope.appScope.dirty = true;
				scope.ngModel.values = [];
				scope.displayValue = null;
				$("#Attr_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]).val('');
				$timeout(() => scope.$apply(), 10);
			}
			scope.changeValue = function(){
				scope.appScope.dirty = true;
				scope.appScope.$broadcast('changeAttributeValue', scope.ngModel);
				if(scope.changeValueCallBack) {
					scope.changeValueCallBack.call();
				}
				$timeout(() => scope.$apply(), 10);
			}
			scope.deleteValue = function(){
				if(scope.ngModel.values[0]) {
					scope.appScope.dirty = true;
				}
				scope.ngModel.values = [];
				scope.ngModel.displayValue = "";
				if(scope.changeValueCallBack) {
					scope.changeValueCallBack.call();
				}
				$timeout(() => {scope.$apply(); return;}, 10);
			};
			document.addEventListener('scroll', function(e){
				if(e.target.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.id == scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]) {
					return
				}
				$(scope.valueElement).blur();
				scope.visible = false;
				$timeout(() => {scope.$apply(); return;}, 10);
			}, true);
			
			scope.$watch("visible", function(newValue, oldValue) {
				
				scope.width = element[0].clientWidth;
				var offset = scope.appModel.getPosition(element[0]);
				var top = offset.y + element[0].clientHeight + 1;
				var left = offset.x;
				scope.top = top + 'px';
				scope.left = left + 'px';
				scope.oldtop = top;
				scope.oldleft = left;
			});
			
			scope.onBlur = function (e) {
				
				if (e.srcElement === document.activeElement) return;
				
				scope.selectedIndex == -1;
				scope.pupUpIsCreated = false;
				var element = $(e.relatedTarget)[0];
				scope.searchData = "";
				
				if(scope.searchEl) {
					scope.searchEl.val('');
				}
				var found = false;
				while (element) {
					
					if(element.id == scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]) {
						found = true;
						break;
					}
					element = element.parentElement;
				}
				if(found) {
					
					$($(e.relatedTarget)[0]).on('blur', function(e) {
						scope.valueElement.onblur(e);
					});
				} else {
					
					scope.visible = false;
					$timeout(() => scope.$apply(), 10);
				}
			};
			
			scope.onFocus = function (e) {
				
				if (e.srcElement !== document.activeElement) return;
				
				if(scope.readonly) {
					return
				}
				scope.selectedIndex = -1;
				if(!scope.searchEl) {
					
					scope.scrollEl = $("#" + scope.prefix + 
							"_PopUp_" + scope.ngModel.categoryKey[0] + 
							"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] + "_ScrollContent");
					scope.searchEl = $("#" + scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] + "_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] + "_searchField");
					
					scope.searchEl.on("keydown", function (e) {
						
						//scope.scrollEl.scrollTop(50);
						if (e.keyCode == 40) { //keydown
							if(scope.selectedIndex + 1 === scope.textData.length) {
								scope.selectedIndex = 0;
							} else {
								scope.selectedIndex++;
							}
						} else if (e.keyCode == 38) { //keyup
							if(scope.selectedIndex === 0) {
								scope.selectedIndex = scope.textData.length - 1;
							} else if(scope.selectedIndex == -1) {
								scope.selectedIndex = 0;
							} else { 
								scope.selectedIndex--;
							}
						} else if (e.keyCode == 13) { //enter
							scope.visible = false;
							if(scope.selectedIndex > 0) {
								let i = 0;
								for(i = 0; i<scope.textData.length; i++) {
									if(i == scope.selectedIndex) {
										scope.selectUser(scope.textData[ i ]);
										break;
									}
								}
							}
						} else if (e.keyCode == 27) { //enter
							scope.visible = false;
							scope.selectedIndex = -1;
						} else {
							scope.selectedIndex = -1;
						}
						//unmanaged code needs to force apply
						$timeout(() => {scope.$apply();
							let sur = $(".selectedUserRow");
							if(sur && sur.length > 0) {
								let eh = scope.scrollEl.height(),
									st = sur.first().position().top,
									sth = sur.first().height();
								if(st > 10) {
									if(st > eh) {
										scope.scrollEl.scrollTop(scope.scrollEl.scrollTop() + st + sth - eh);
									}
								} else {
									scope.scrollEl.scrollTop(scope.scrollEl.scrollTop() + st - eh)
								}
							}
						}, 10);
					});
				}
				
				if(scope.pupUpIsCreated) {
					$timeout(() => {
						scope.visible = true;
						scope.$apply();
					}, 20);
				} else {
					
					//if was't click on popup list.
					scope.visible = true;
					
					if(scope.staticdata) {
						//scope.searchEl.delay(10).focus().select();
						scope.textData = scope.staticdata;
						$timeout(() => {
							scope.$apply();
						});
					} else {
						scope.getSearchContent('')
						.then(function(res) {
							
							scope.visible = true;
							$timeout(() => {
								scope.$apply();
								scope.searchEl.delay(10).focus().select();
							}, 10);
						})
						.caught(function(err) {
							scope.modalScope.alert("Error", err.message, "error");
						})
					}
				}
			};
			
			scope.getSearchContent = function(v) {
				
				scope.textData = scope.ngModel.ValidValues;
				return Promise.resolve(true);
			};
			scope.selectTextValue = function(row) {
				
				let displayValue = row;
				$("#" + scope.prefix + "_Attr_" + scope.ngModel.categoryKey[0] + "_" + scope.ngModel.ID +  "_" + scope.ngModel.categoryKey[1]).val(displayValue);
				scope.ngModel.displayValue = displayValue;
				
				if(scope.ngModel.values[0] != row) {
					scope.ngModel.values[0] = row;
					scope.appScope.dirty = true;
					if(scope.changeValueCallBack) {
						scope.changeValueCallBack.call();
					}
					$timeout(() => scope.$apply(), 10);
				}
				scope.ngModel.values[ 0 ] = row;
				scope.visible = false;
				$timeout(() => scope.$apply(), 10);
			};
			
			$("#" + scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]).remove();
			
			var template = "<div ng-include=\"'" + scope.popupTemplate + "'\"></div>";
			var searchPopup = $compile(template)(scope);
			var parentElement = document.body; 
			parentElement.appendChild(searchPopup[0]);
		}
	}
} ])
.directive("textareaField", ["$compile", "$timeout", function ($compile, $timeout) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel:'=?',
			prefix:'=?',
			imgPrefix:'=?',
			modalScope:'=?',
			appScope:'=?',
			appModel:'=?',
			editTextDialog:'=?',
			changeValueCallBack:'&',
			readonly:'=?',
			dirty:'='
		},
		require: 'ngModel',
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/textAreaFieldAttr.html",
		link: function (scope, element, attrs, controller) {
			scope.gv = gv;
			if(!scope.editTextDialog) {
				if(scope.appScope.editTextDialog) {
					scope.editTextDialog = scope.appScope.editTextDialog;
				}
			}
			scope.prefix = (scope.prefix) ? scope.prefix : '';
			if(scope.appScope && scope.appScope.allAttrs) {
				let o;
				for(o of Object.keys(scope.appScope.allAttrs)) {
					let b = o.split(',');
					let oCatID = parseInt(b[0].slice(1, b[0].length)); 
					if(oCatID == scope.ngModel.categoryKey[0]){
						let i;
						for(i of scope.appScope.allAttrs[ o ].Children) {
							if(i.ID == scope.ngModel.ID && !i.instance) {
								i.instance = scope;
							} 
						}
					}
				}
			}
			scope.deleteValue = function(){
				scope.appScope.dirty = true;
				scope.ngModel.values = [];
				scope.displayValue = null;
				$("#Attr_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]).val('');
				$timeout(() => scope.$apply(), 10);
			}
			scope.changeValue = function(){
				scope.appScope.dirty = true;
				scope.appScope.$broadcast('changeAttributeValue', scope.ngModel);
				if(scope.changeValueCallBack) {
					scope.changeValueCallBack.call();
				}
				$timeout(() => scope.$apply(), 10);
			};
			scope.editText = function() {
				return scope.editTextDialog.show("Edit value for attribute: " + scope.ngModel.DisplayName, scope.ngModel.values[0], scope.readonly)
					.then(function(res) {
					if(res.ok && res.data) {
						if(scope.ngModel.values[0] != res.data) {
							scope.appScope.dirty = true;
							$timeout(() => scope.$apply(), 10);
						}
						scope.ngModel.values[0] = res.data;
						scope.appScope.$broadcast('changeAttributeValue', scope.ngModel);
						if(scope.changeValueCallBack) {
							scope.changeValueCallBack.call();
						}
					} else {
						if(!res.ok) {
							throw new Error(res.errMsg);
						} else {
							return null;
						}
					}
				})
				.caught(function(err) {
					$timeout(() => scope.modalScope.alert("Message", err.message, "error"), 10);
				})
				.finally(function() {
					$timeout(() => scope.$apply(), 10);
				})
			};
		}
	}
} ])
.directive("textRadioField", ["$compile", "$timeout", function ($compile, $timeout) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel:'=?',
			prefix:'=?',
			imgPrefix:'=?',
			modalScope:'=?',
			appScope:'=?',
			appModel:'=?',
			editTextDialog:'=?',
			changeValueCallBack:'&',
			readonly:'=?',
			dirty:'='
		},
		require: 'ngModel',
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/textRadioFieldAttr.html",
		link: function (scope, element, attrs, controller) {
			scope.gv = gv;
			scope.prefix = (scope.prefix) ? scope.prefix : '';
			scope.validValues = scope.ngModel.ValidValues;
			scope.value = scope.ngModel.values[0];
			scope.extensionValue = "";
			scope.id = scope.prefix + "_Attr_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1];
			if(scope.appScope && scope.appScope.allAttrs) {
				let o;
				for(o of Object.keys(scope.appScope.allAttrs)) {
					let b = o.split(',');
					let oCatID = parseInt(b[0].slice(1, b[0].length)); 
					if(oCatID == scope.ngModel.categoryKey[0]){
						let i;
						for(i of scope.appScope.allAttrs[ o ].Children) {
							if(i.ID == scope.ngModel.ID && !i.instance) {
								i.instance = scope;
							} 
						}
					}
				}
			}
			scope.selectValue = function(value) {
				
				if(value != scope.ngModel.ValueIndicatingExtension) {
					scope.ngModel.values[ 0 ] = value;
					$("#" + scope.id + "_extension").css('display', 'none');
					$("#" + scope.id + "_LabelExtension").css('display', 'none');
				} else {
					scope.ngModel.values[ 0 ] = scope.extensionValue;
					$("#" + scope.id + "_extension").css('display', 'inherit');
					$("#" + scope.id + "_LabelExtension").css('display', 'inherit');
				}
				scope.changeValue();
			}
			scope.deleteValue = function(){
				scope.appScope.dirty = true;
				scope.ngModel.values = [];
				scope.displayValue = null;
				$("#Attr_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]).val('');
				$timeout(() => scope.$apply(), 10);
			}
			scope.changeValue = function(){
				scope.appScope.dirty = true;
				scope.appScope.$broadcast('changeAttributeValue', scope.ngModel);
				if(scope.changeValueCallBack) {
					scope.changeValueCallBack.call();
				}
				$timeout(() => scope.$apply(), 10);
			};
			scope.changeExtValue = function() {
				scope.changeValue();
				scope.ngModel.values[ 0 ] = $("#" + scope.id + "_extension").val();
				scope.extensionValue = scope.ngModel.values[ 0 ];
			};
			scope.init = function(){
				var i = 0, isExt = (scope.value) ? true : false;
				for(i = 0; i < scope.validValues.length; i++){
					if(scope.validValues[ i ] == scope.value && scope.value != scope.ngModel.ValueIndicatingExtension) {
						$("#" + scope.id + "_extension").css('display', 'none');
						$("#" + scope.id + "_LabelExtension").css('display', 'none');
						isExt = false;
					}
				}
				if(isExt) {
					scope.extensionValue = scope.value;
					for(i = 0; i <  scope.validValues.length; i++) {
						if($("#" + scope.id + "_" + i).val() == scope.ngModel.ValueIndicatingExtension) {
							$("#" + scope.id + "_" + i).prop('checked', true);
							$("#" + scope.id + "_extension").css('display', 'inherit');
							$("#" + scope.id + "_LabelExtension").css('display', 'inherit');
						}
					}
				}
				
			};
			$timeout(() => scope.$apply(), 10);
		}
	}
} ])
.directive("integerField", ["$compile", "$timeout", function ($compile, $timeout) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel:'=?',
			prefix:'=?',
			imgPrefix:'=?',
			modalScope:'=?',
			appScope:'=?',
			changeValueCallBack:'&',
			appModel:'=?',
			readonly:'=?',
			dirty:'='
		},
		require: 'ngModel',
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/integerFieldAttr.html",
		link: function (scope, element, attrs, controller) {
			
			scope.prefix = (scope.prefix) ? scope.prefix : '';
			if(scope.appScope && scope.appScope.allAttrs) {
				let o;
				for(o of Object.keys(scope.appScope.allAttrs)) {
					let b = o.split(',');
					let oCatID = parseInt(b[0].slice(1, b[0].length)); 
					if(oCatID == scope.ngModel.categoryKey[0]){
						let i;
						for(i of scope.appScope.allAttrs[ o ].Children) {
							if(i.ID == scope.ngModel.ID && !i.instance) {
								i.instance = scope;
							} 
						}
					}
				}
			}
			scope.deleteValue = function(){
				scope.appScope.dirty = true;
				scope.ngModel.values = [];
				scope.displayValue = null;
				$("#Attr_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]).val('');
				$timeout(() => scope.$apply(), 10);
			}
			scope.changeValue = function(){
				scope.appScope.dirty = true;
				scope.appScope.$broadcast('changeAttributeValue', scope.ngModel);
				if(scope.changeValueCallBack) {
					scope.changeValueCallBack.call();
				}
				$timeout(() => scope.$apply(), 10);
			}
		}
	}
} ])
.directive("dictionary", ["$compile", "$timeout", function ($compile, $timeout) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel:'=?',
			prefix:'=?',
			changeValueCallBack:'&',
			imgPrefix:'=?',
			modalScope:'=?',
			appModel:'=?',
			appScope:'=?',
			readonly:'=?',
			dirty:'='
		},
		require: 'ngModel',
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/dictionaryAttr.html",
		link: function (scope, element, attrs, controller) {
			scope.popupTemplate = "../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/dictionaryCascadeAttrPopUp.html";
			scope.visible = false;
			scope.loadingDisplayValue = false;
			scope.prefix = (scope.prefix) ? scope.prefix : '';
			scope.oldColumns = null;
			scope.$watch(function() {}, function (value) {
				//Code you want to be run after rendering changes 
				scope.valueElement = element.find('input')[0];
				scope.valueElement.onfocus = scope.onFocus;
				scope.valueElement.onblur = scope.onBlur;
			});
			if(scope.appScope && scope.appScope.allAttrs) {
				let o;
				for(o of Object.keys(scope.appScope.allAttrs)) {
					let b = o.split(',');
					let oCatID = parseInt(b[0].slice(1, b[0].length)); 
					if(oCatID == scope.ngModel.categoryKey[0]){
						let i;
						for(i of scope.appScope.allAttrs[ o ].Children) {
							if(i.ID == scope.ngModel.ID && !i.instance) {
								i.instance = scope;
							} 
						}
					}
				}
			}
			//scope.imgPrefix = gv.imgPrefix;
			scope.loadingHide = false;
			scope.pupUpIsCreated = false;
			
			scope.deleteValue = function(){
				if(scope.ngModel.values[0]) {
					scope.appScope.dirty = true;
				}
				scope.ngModel.values = [];
				scope.ngModel.displayValue = "";
				$timeout(() => scope.$apply(), 10);
			};
			document.addEventListener('click', function(e) {
				var element = $(e.target)[0];
				var found = false;
				while (element) {
					if(element.id == scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] ||
						element.id == scope.prefix + "_Attr_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]){
						found = true;
						break;
					}
					element = element.parentElement;
				}
				
				if(!found) {
					scope.visible = false;
					$timeout(() => { scope.$apply(); return }, 10);
				}
			
			}, true);
			document.addEventListener('scroll', function(e){
				//Horizontal scroll
				var element = $(e.target)[0];
				var found = false;
				while (element) {
					if(element.id == scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] ||
						element.id == scope.prefix + "_Attr_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]){
						found = true;
						break;
					}
					element = element.parentElement;
				}
				
				if(found) {
					return
				}
				
				$(scope.valueElement).blur();
				scope.visible = false;
				$timeout(() => { scope.$apply(); return }, 10);
			}, true);
			scope.$watch("visible", function(newValue, oldValue) {
				
				scope.width = element[0].clientWidth;
				var offset = scope.appModel.getPosition(element[0]);
				var top = offset.y + element[0].clientHeight + 1;
				var left = offset.x;
				scope.top = top + 'px';
				scope.left = left + 'px';
				scope.oldtop = top;
				scope.oldleft = left;
			});
			
			scope.onBlur = function (e) {
				
				var element = $(e.relatedTarget)[0];
				var found = false;
				while (element) {
					
					if(element.id == scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]){
						found = true;
						break;
					}
					element = element.parentElement;
				}
				if(found) {
					$($(e.relatedTarget)[0]).on('blur', function(e) {
						scope.valueElement.onblur(e);
					});
				} else {
					scope.visible = false;
					$timeout(() => { scope.$apply(); return }, 10);
				}
			};
			
			scope.onFocus = function(e) {
				
				if(scope.readonly) {
					return
				}
				if(scope.pupUpIsCreated) {
					$timeout(() => {scope.visible = true; scope.$apply();}, 10);
				} else {
					
					// if was't click on popup list.
					scope.visible = true;
					return scope.appModel.getTableColumns(scope)
					.then(function(res) {
						scope.pupUpIsCreated = true;
						scope.columns = res.data.columns;
						scope.loadingHide = true;
						for(i = 0; i < scope.columns.length; i++) {
							
							if(scope.columns[i]['name'] != 'Attr_RecordID') {
								scope.columns[i]['width'] = '30px';
							}
							
							scope.columns[i]['itemTemplate'] = function(value) { 
								return "<div title='" + value + "' style='width 200px;'>" + value + "</div>" 
							};
							
							scope.columns[i]['headerTemplate'] = function() { 
								return "<div title='" + args[1].title + "' style='font-weight:bold;width 200px;'>" + args[1].title + "</div>" 
							};
							if(i > 0 && scope.columns.length < 4) {
								
								scope.columns[i]['width'] = '100%';
							}
						}
						if(!scope.grid || !_.isEqual(JSON.stringify(scope.oldColumns), JSON.stringify(scope.columns))) {
							scope.oldColumns = scope.columns;
							$timeout(function() {
								$("#" + scope.prefix + "_Grid_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]).jsGrid({
									//width: "600px",
									height: "100%",
									filtering: true,
									editing: false,
									sorting: true,
									paging: true,
									pageLoading: true,
									autoload: true,
									pageSize: 30,
									pageButtonCount: 3,
									pagerFormat: "&nbsp;&nbsp; {first} {prev} {pages} {next} {last} &nbsp;&nbsp;total: {itemCount}",
									pagePrevText: "<img src='" + scope.imgPrefix + "kpodocextension/DigitalCatalog/img/prev1.png' width='16' height='16'>",
									pageNextText: "<img src='" + scope.imgPrefix + "kpodocextension/DigitalCatalog/img/next1.png' width='16' height='16'>",
									pageFirstText: "<img src='" + scope.imgPrefix + "kpodocextension/DigitalCatalog/img/double-prev.png' width='16' height='16'>",
									pageLastText: "<img src='" + scope.imgPrefix + "kpodocextension/DigitalCatalog/img/double-next.png' width='16' height='16'>",
									width:'100%',
									height: 290,
									pageNavigatorNextText: "&#8230;",
									pageNavigatorPrevText: "&#8230;",
									fields: scope.columns,
									loadIndicator: function(config) {
										var container = config.container[0];
										var spinner = new Spinner();
										return {
											show: function() {
												spinner.spin(container);
											},
											hide: function() {
												spinner.stop();
											}
										};
									},
									rowClick: function(args) {
										
										return scope.appModel.getDictionaryData(args.item, scope)
										.then(function(res) {
											scope.modalScope.close();
										})
										.caught(function(err) {
											scope.modalScope.alert("Error", err.message, "error");
										})
										.finally(function() {
											scope.$apply();
										})
									},
									controller: {
										
										loadData: function(filters) {
											return scope.appModel.getTableData(filters, scope)
											.then(function(res) {
												return {
													data : res.rawData.data,
													itemsCount : res.totalCount
												}
											})
										}
									}
								})
								$(".jsgrid-grid-header").attr("style", "overflow-y:scroll!important;overflow-x:hidden!important");
							}, 20);
						} else {
							$timeout(function() {
								scope.grid = $("#"+ scope.prefix + "_Grid_" +  + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" +scope.ngModel.categoryKey[1]).jsGrid('loadData');
							}, 20);
						}
					})
					.caught(function(err) {
						scope.modalScope.alert("Error", err.message, "error");
					})
					.finally(function(){
						$timeout(() => scope.$apply(), 10);
					})
				}
			};
			$("#" + scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]).remove();
			var template =	"<div ng-include=\"'" + scope.popupTemplate + "'\"></div>";
			var searchPopup = $compile(template)(scope);
			var parentElement = /*document.getElementsByClassName("modal-dialog")[0] ||*/ document.body; 
			parentElement.appendChild(searchPopup[0]);
			
			$timeout(function(){
				if(scope.ngModel.values[ 0 ] && !scope.ngModel.displayValue) {
					scope.loadingDisplayValue = true;
					return scope.appModel.getDictionaryData(scope.ngModel, scope, scope.ngModel.values[ 0 ])
					.then(function(res) {
						scope.loadingDisplayValue = false;
					})
					.caught(function(err) {
						console.log(err.message);
					})
				}
			});
		}
	}
} ])
.directive("cascadeDictionary", ["$compile", "$timeout", function ($compile, $timeout) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel:'=?',
			prefix:'=?',
			changeValueCallBack:'&',
			modalScope:'=?',
			imgPrefix:'=?',
			appModel:'=?',
			appScope:'=?',
			readonly:'=?',
			dirty:'='
		},
		require: 'ngModel',
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/dictionaryCascadeAttr.html",
		link: function (scope, element, attrs, controller) {
			scope.oldColumns = null;
			scope.prefix = (scope.prefix) ? scope.prefix : '';
			scope.loadingDisplayValue = false;
			scope.popupTemplate = "../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/dictionaryCascadeAttrPopUp.html";
			scope.visible = false;
			
			scope.$watch(function() {}, function (value) {
				//Code you want to be run after rendering changes 
				scope.valueElement = element.find('input')[0];
				scope.valueElement.onfocus = scope.onFocus;
				scope.valueElement.onblur = scope.onBlur;
			});
			
			//scope.imgPrefix = gv.imgPrefix;
			scope.loadingHide = false;
			scope.pupUpIsCreated = false;
			
			if(scope.appScope && scope.appScope.allCascadeDictionariesAttributes) {
				
				for(i of scope.appScope.allCascadeDictionariesAttributes) {
					if(i.categoryKey[0] == scope.ngModel.categoryKey[0] && 
						i.categoryKey[1] == scope.ngModel.categoryKey[1] && 
						scope.ngModel.ID == i.ID && !i.instance) {
						
						i.instance = scope;
					}
				}
			}
			if(scope.appScope && scope.appScope.allAttrs) {
				let o;
				for(o of Object.keys(scope.appScope.allAttrs)) {
					let b = o.split(',');
					let oCatID = parseInt(b[0].slice(1, b[0].length)); 
					if(oCatID == scope.ngModel.categoryKey[0]){
						let i;
						for(i of scope.appScope.allAttrs[ o ].Children) {
							if(i.ID == scope.ngModel.ID && !i.instance) {
								i.instance = scope;
							} 
						}
					}
				}
			}
			
			scope.deleteValue = function(){
				if(scope.ngModel.values[0]) {
					scope.appScope.dirty = true;
				}
				scope.ngModel.values = [];
				scope.ngModel.displayValue = "";
				$timeout(() => scope.$apply(), 10);
			};
			document.addEventListener('click', function(e) {
				var element = $(e.target)[0];
				var found = false;
				while (element) {
					if(element.id == scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] ||
						element.id == scope.prefix + "_Attr_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]){
						found = true;
						break;
					}
					element = element.parentElement;
				}
				
				if(!found) {
					scope.visible = false;
					$timeout(() => { scope.$apply(); return }, 10);
				}
			
			}, true);
			document.addEventListener('scroll', function(e){
				//Horizontal scroll
				var element = $(e.target)[0];
				var found = false;
				while (element) {
					if(element.id == scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] ||
						element.id == scope.prefix + "_Attr_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]){
						found = true;
						break;
					}
					element = element.parentElement;
				}
				
				if(found) {
					return
				}
				
				$(scope.valueElement).blur();
				scope.visible = false;
				$timeout(() => {scope.$apply(); return }, 10);
			}, true);
			
			scope.$watch("visible", function(newValue, oldValue) {
				
				scope.width = element[0].clientWidth;
				var offset = scope.appModel.getPosition(element[0]);
				var top = offset.y + element[0].clientHeight + 1;
				var left = offset.x;
				scope.top = top + 'px';
				scope.left = left + 'px';
				scope.oldtop = top;
				scope.oldleft = left;
			});
			
			scope.onBlur = function (e) {
				
				scope.pupUpIsCreated = false;
				var element = $(e.relatedTarget)[0];
				var found = false;
				while (element) {
					
					if(element.id == scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]) {
						found = true;
						break;
					}
					element = element.parentElement;
				}
				if(found) {
					$($(e.relatedTarget)[0]).on('blur', function(e) {
						scope.valueElement.onblur(e);
					});
				} else {
					scope.visible = false;
					$timeout(() => {scope.$apply(); return }, 10);
				}
				
			};
			
			scope.onFocus = function (e) {
				if(scope.readonly) {
					return
				}
				if(scope.pupUpIsCreated) {
					$timeout(() => { scope.visible = true; scope.$apply(); }, 10);
				} else {
					
					// if was't click on popup list.
					scope.visible = true;
					return scope.appModel.getTableColumns(scope)
					.then(function(res) {
						scope.pupUpIsCreated = true;
						scope.columns = res.data.columns;
						scope.loadingHide = true;
						for(i = 0; i < scope.columns.length; i++) {
							
							if(scope.columns[i]['name'] != 'Attr_RecordID') {
								scope.columns[i]['width'] = '30px';
							}
							
							scope.columns[i]['itemTemplate'] = function(value) { 
								return "<div title='" + value + "' style='width 200px;'>" + value + "</div>" 
							};
							
							scope.columns[i]['headerTemplate'] = function() { 
								return "<div title='" + args[1].title + "' style='font-weight:bold;width 200px;'>" + args[1].title + "</div>" 
							};
							if(i > 0 && scope.columns.length < 4) {
								
								scope.columns[i]['width'] = '100%';
							}
						}
						
						if(!scope.grid || !_.isEqual(JSON.stringify(scope.oldColumns), JSON.stringify(scope.columns))) {
							
							scope.oldColumns = scope.columns;
							$timeout(function() {
								scope.grid = $("#" + scope.prefix + "_Grid_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" +scope.ngModel.categoryKey[1]).jsGrid({
									width: "100%",
									height: "100%",
									filtering: true,
									editing: false,
									sorting: true,
									autobind: true,
									paging: true,
									pageLoading: true,
									autoload: true,
									pageSize: 30,
									pageButtonCount: 3,
									pagerFormat: "&nbsp;&nbsp; {first} {prev} {pages} {next} {last} &nbsp;&nbsp;total: {itemCount}",
									pagePrevText: "<img src='" + scope.imgPrefix + "kpodocextension/DigitalCatalog/img/prev1.png' width='16' height='16'>",
									pageNextText: "<img src='" + scope.imgPrefix + "kpodocextension/DigitalCatalog/img/next1.png' width='16' height='16'>",
									pageFirstText: "<img src='" + scope.imgPrefix + "kpodocextension/DigitalCatalog/img/double-prev.png' width='16' height='16'>",
									pageLastText: "<img src='" + scope.imgPrefix + "kpodocextension/DigitalCatalog/img/double-next.png' width='16' height='16'>",
									width:'100%',
									height: 290,
									pageNavigatorNextText: "&#8230;",
									pageNavigatorPrevText: "&#8230;",
									fields: scope.columns,
									loadIndicator: function(config) {
										var container = config.container[0];
										var spinner = new Spinner();
										return {
											show: function() {
												spinner.spin(container);
											},
											hide: function() {
												spinner.stop();
											}
										};
									},
									rowClick: function(args) {
										scope.visible = false;
										// check and rebuild all cascade attribute
										// if this attribute is primary then find all secondary
										let cParams = [], rParams = [], ca, ca1, sd, go = false;
										if(scope.appScope && scope.appScope.allCascadeDictionariesAttributes) {
											for(ca of scope.appScope.allCascadeDictionariesAttributes) {
												if((	ca.categoryKey[ 0 ] == scope.ngModel.categoryKey[ 0 ] && 
														ca.categoryKey[ 1 ] == scope.ngModel.categoryKey[ 1 ] &&
														ca.ID == scope.ngModel.ID)) {
													
													if(scope.ngModel.values[ 0 ] != args.item[ ca.CurrentPrimaryKey ]) {
														scope.appScope.dirty = true; 
													}
													ca.values = [ args.item[ca.CurrentPrimaryKey] ];
													go = true;
													break;
												}
											}
											
											if(go && scope.ngModel.secondaryDicts.length > 0) {
												for(sd of ca.secondaryDicts) {
													for(ca1 of scope.appScope.allCascadeDictionariesAttributes) {
														if(ca1.DictionaryID == sd.SecondaryDictID) {
															
															cParams.push({
																AndOr: sd.AndOr,
																ID: sd.ID,
																Order: sd.Order,
																primaryDictID: sd.PrimaryDictID,
																secondaryDictID: sd.SecondaryDictID,
																primaryValueData: {
																	type:'cascadeAttribute',
																	value: args.item[ca.CurrentPrimaryKey]
																}
															});
															rParams.push([{
																"func" : "kpodictionaries.getLiveSearchDataForAttribute",
																"currentDictionaryID" : ca1.DictionaryID,
																"DictionaryTableName" : ca1.DictionaryTableName,
																"CurrentPrimaryKey" : ca1.CurrentPrimaryKey,
																"instanceType" : "cascadeAttribute",
																"currentValue" : ca1.values[0],
																"totalValuesCount" : 0,
																cascadeAttrsParemeters: JSON.stringify(cParams)
															}, ca1])
														}
													}
												}
											}
										}
										let item = args.item;
										scope.modalScope.loading("Please wait.");
										if(rParams.length > 0) {
											return Promise.map(rParams,  function(param) {
												return scope.appModel.checkClearSecondaryValue(param[ 0 ])
												.then(function(res) {
													if(res.ok && res.data.length == 0) {
														param[ 1 ].values = [];
														param[ 1 ].displayValue = '';
														if(param[ 1 ].instance) {
															
															param[ 1 ].instance.ngModel.values = [];
															param[ 1 ].instance.ngModel.displayValue = '';
															//reinit data source
														}
													}
													return scope.appModel.getDictionaryData(item, scope)
													.then(function() {
														scope.modalScope.close();
													})
													.caught(function(err) {
														scope.modalScope.alert("Error", err.message, "error");
													})
													.finally(function() {
														$timeout(function(){
															scope.$apply();
														});
													})
												})
											})
										} else {
											return scope.appModel.getDictionaryData(item, scope)
											.then(function() {
												scope.modalScope.close();
											})
											.caught(function(err) {
												scope.modalScope.alert("Error", err.message, "error");
											})
											.finally(function() {
												$timeout(function(){
													scope.$apply();
												});
											})
										}
									},
									controller: {
										
										loadData: function(filters) {
											
											let ca, ca1, pd, cParams=[], go = false;
											if(scope.appScope && scope.appScope.allCascadeDictionariesAttributes) {
												for(ca of scope.appScope.allCascadeDictionariesAttributes) {
													if((	ca.categoryKey[ 0 ] == scope.ngModel.categoryKey[ 0 ] &&
															ca.categoryKey[ 1 ] == scope.ngModel.categoryKey[ 1 ] &&
															ca.ID == scope.ngModel.ID)) {
														go = true;
														break;
													}
												}
												if(go && scope.ngModel.primaryDicts.length > 0 && ca.instance && ca.instance.ngModel) {
													for(pd of ca.primaryDicts) {
														let pdVal = null;pdType = null;
														for(ca1 of scope.appScope.allCascadeDictionariesAttributes) {
															if(ca1.DictionaryID == pd.PrimaryDictID) {
																pdVal = ca1.values[0];
																pdType = ca1.Type;
																break;
															}
														}
														cParams.push({
															AndOr: pd.AndOr,
															ID: pd.ID,
															Order: pd.Order,
															primaryDictID: pd.PrimaryDictID,
															secondaryDictID: pd.SecondaryDictID,
															primaryValueData: {
																type:'cascadeAttribute',
																value: pdVal
															}
														});
													}
												}
											}
											return scope.appModel.getTableData(filters, scope, cParams)
											.then(function(res) {
												return {
													data : res.rawData.data,
													itemsCount : res.totalCount
												}
											})
										}
									}
								})
								
								$(".jsgrid-grid-header").attr("style", "overflow-y:scroll!important;overflow-x:hidden!important");
							}, 20);
						} else {
							$timeout(function(){
								scope.grid = $("#"+ scope.prefix + "_Grid_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" +scope.ngModel.categoryKey[1]).jsGrid('loadData');
							}, 20)
						}
					})
					.caught(function(err) {
						scope.modalScope.alert("Error", err.message, "error");
					})
					.finally(function(){
						$timeout(function(){ scope.$apply(); }, 20);
					})
				}
			};
			$("#" + scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]).remove();
			var template =	"<div ng-include=\"'" + scope.popupTemplate + "'\"></div>";
			var searchPopup = $compile(template)(scope);
			var parentElement = /*document.getElementsByClassName("modal-dialog")[0] ||*/ document.body; 
			parentElement.appendChild(searchPopup[0]);
			
			$timeout(function(){
				if(scope.ngModel.values[ 0 ] && !scope.ngModel.displayValue) {
					scope.loadingDisplayValue = true;
					return scope.appModel.getDictionaryData(scope.ngModel, scope, scope.ngModel.values[ 0 ])
					.then(function(res) {
						scope.loadingDisplayValue = false;
					})
					.caught(function(err) {
						console.log(err.message);
					})
				}
			});
		}
	}
} ]);