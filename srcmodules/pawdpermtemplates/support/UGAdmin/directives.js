angular.module( "Directives", ["ng"] )
.directive('maincontent', function ($window) {
	return function (scope, element) {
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
			scope.style = function () {
				 return {
					'width': '100%',
					'height': ( newValue.h - 285 )
				 };
			};
		}, true);
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){ 
			scope.$apply();
		});
	};
})
.directive( "uploadFile", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			imgPrefix:"@",
			headerText:"@",
			headerSrc:"@",
			extension:"@",
			nameValidator:"@",
			serverFunc:"@",
			messageScope:"=",
			directiveScope:"="
		},
		templateUrl:	"../img/pawdpermtemplates/UGAdmin/templates/uploadFile.html",
		require: "ngModel",
		link: function ( scope, element, attrs, controller ) {
			
			scope.eHeight = 115;
			scope.eWidth = 600;
			scope.uploadDisabled = true;
			scope.directiveScope = scope;
			
			
			element.ready(function() {
				scope.fileElement = document.getElementById("uploadBtn_" + scope.id );
				scope.viewElement = document.getElementById("uploadFile_" + scope.id );
				scope.fileElement.onchange = function () {
					scope.viewElement.value = this.value.replace("C:\\fakepath\\", "");
				};
				
				scope.fileElement.addEventListener("change", function() {
					// Check that the file extension is supported.
					// If not, clear the input.
					var hasInvalidFiles = false;
					for (var i = 0; i < this.files.length; i++) {
						var file = this.files[i];
						scope.fileName = file.name;
						if ( !file.name.toLowerCase().endsWith( scope.extension.toLowerCase() ) ) {
							hasInvalidFiles = true;
						}
					}
					if( hasInvalidFiles ) {
						
						scope.uploadDisabled = true;
						scope.modalScope.alert("", "Unsupported file selected.", "warning");
						$timeout( function() {
							scope.fileElement.value = "";
							scope.viewElement.value = "";
							scope.$apply();
						});
					}
					scope.uploadDisabled = false;
				});
			});
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			scope.validate = function(){
				var file = scope.fileElement.files[0];
				
				if (file && file.name.match( scope.nameValidator )){
					scope.uploadDisabled = false;
					return true;
				} else {
					scope.modalScope.alert("", gv_vars.tr.TheFileNameDoesNotMatchTheTemplate, "message");
					scope.fileElement.value = "";
					scope.viewElement.value = "";
					scope.uploadDisabled = false;
					return false;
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
			
			scope.show = function( hTxt ) {
				scope.headerText = hTxt;
				scope.fileName = "";
				scope.isShow = true;
				scope.reurnData = null;
				$( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );	
				scope.dialog	= document.getElementById( scope.id + "_content" );
				return new Promise( function( resolve, reject ) {
					
					scope.eventInterval = window.setInterval( function() {
						if( !scope.isShow ) {
							
							angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
							window.clearInterval( scope.eventInterval );
							scope.eventInterval = null;
							$timeout(function() {
								scope.$apply();
							});
							return resolve( scope.reurnData );
						}
					}, 300 );
				} );
			};
			scope.choseFile = function() {
				scope.fileElement.click();
			};
			scope.closeWindow = function() {
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
				if( scope.fileElement.files.length > 0 ){
					scope.isShow = false;
					scope.fileElement.value = "";
					scope.viewElement.value = "";
					scope.uploadDisabled = true;
				}
			};
			scope.upload = function(){
				scope.modalScope.loading( "Please wait." );
				var formData = new FormData();
				formData.append( "func", scope.serverFunc );
				formData.append( "file", scope.fileElement.files[0] );
				formData.append( "parentID", scope.parentNodeId );
				formData.append( "uploadedFileName", scope.fileName );
				return Promise.resolve( $.ajax({
					type: "POST",
					url: gv.urlPrefix,
					processData: false,
					contentType: false,
					data: formData
				}) )
				.then( function( res ){
					if( res.ok ) {
						scope.reurnData = res;
						scope.closeWindow();
					} else {
						scope.modalScope.close();
						throw new Error( res.errMsg )
					}
					scope.modalScope.close();
					return;
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.modalScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
			};
			angular.element( document ).ready( function() {
				$( '#' + scope.id + '_content' ).draggable( { handle:'.popup_block_header_text' } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
} ] )
.directive( "liveSearchRequest", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			liveSearchCallback: '&',
			liveSearchSelect: '=?',
			liveSearchSelectCallback: '&',
			blur: '&ngBlur',
			ngModel: '=?',
			ngChange: '&',
			blocked: '=',
			containerId: '@',
			nameId: '@',
			liveSearchItemTemplate: '@',
			liveSearchWaitTimeout: '=?',
			liveSearchMaxResultSize: '=?',
			recordModel: '=?',
			liveSearchMaxlength: '=?',
			liveSearchQuery: '=',
			placeholder: "@"
		},
		require: 'ngModel',
		template:	"<div>" +
					"	<input type='hidden' ng-model='id'/>" +
					"	<input type='text' ng-model='ngModel.oName' id='{{nameId}}' autocomplete='off' ng-disabled='blocked' placeholder='{{placeholder}}' ng-blur='blur' style='width:99%;'/>" +
					"</div>",
		link: function ( scope, element, attrs, controller ) {
			var timeout;
			
			scope.id = ( scope.ngModel && scope.recordModel.fieldValue && scope.ngModel[scope.recordModel.fieldValue] ) ? scope.ngModel[scope.recordModel.fieldValue] : -1;
			scope.name = ( scope.ngModel && scope.recordModel.fieldName && scope.ngModel[scope.recordModel.fieldName] ) ? scope.ngModel[scope.recordModel.fieldName] : "";
			scope.results = [];
			scope.visible = false;
			scope.selectedIndex = -1;
			scope.selectedChanged = 0;
			scope.tagScope = scope; 
			scope.select = function ( index ) {
				scope.selectedIndex = index;
				scope.visible = false;
			};
			
			var elementName = element.find('input')[1],
				elementId = element.find('input')[0];
			
			scope.isSelected = function ( index ) {
				return ( scope.selectedIndex === index );
			};
			
			scope.$watch("selectedChanged", function( newValue, oldValue ) {
				var item = scope.results[scope.selectedIndex];
				
				if( item ) {
					if( attrs.liveSearchSelectCallback ) {
					
						var name = item[scope.recordModel.fieldName];
						var val = item[scope.recordModel.fieldValue];
						angular.element(elementName).val( name );
						angular.element(elementId).val( val );
						
						scope.ngModel[scope.recordModel.fieldName] = name;
						scope.ngModel[scope.recordModel.fieldValue] = val.toString();
						
						angular.element(elementId).focusout();
						scope.liveSearchSelectCallback.call();
						scope.ngChange()
					} else {
						if ( attrs.liveSearchSelect ) {
							element.val( item[ attrs.liveSearchSelect ] );
						}
						else {
							element.val(item);
						}
					}
				}
			});
			
			scope.$watch( "visible", function( newValue, oldValue ) {
				
				if(newValue === false) {
					return;
				}
				scope.width = element[0].clientWidth;
				var offset = getPosition( element[0] );
				var top = offset.y + element[0].clientHeight + 1;
				var left = offset.x;
				scope.top = top + 'px';
				scope.left = left + 'px';
				scope.oldtop = top;
				scope.oldleft = left;
			} );
			
			setInterval( function() {  
				var offset = getPosition( element[0] );
				var top = offset.y + element[0].clientHeight + 1;
				var left = offset.x;
				var posChenged = false;
				if( scope.oldtop != top ) {
					scope.top = offset.y + element[0].clientHeight + 1 + 'px';
					scope.oldtop = top;
					posChenged = true;
				}
				if( scope.oldleft != left ) {
					scope.left = offset.x + 'px';
					posChenged = true;
				}
				if( posChenged ) {
					scope.$apply();
				}
			}, 50 ); 
			
			elementName.onkeydown = function ( e ) {
				//keydown
				if ( e.keyCode == 40 ) {
					if( scope.selectedIndex + 1 === scope.results.length ) {
						scope.selectedIndex = 0;
					} else {
						scope.selectedIndex++;
					}
				} else if ( e.keyCode == 38 ) { //keyup
					if( scope.selectedIndex === 0 ) {
						scope.selectedIndex = scope.results.length - 1;	
					} else if( scope.selectedIndex == -1 ) {
						scope.selectedIndex = 0;
					} else { 
						scope.selectedIndex--;
					}
				}
				//keydown or keyup
				if ( e.keyCode == 13 ) {
					scope.selectedChanged++;
					scope.visible = false;
					scope.$apply();
					return false;
				}
				//unmanaged code needs to force apply
				scope.$apply();
			};
			
			elementName.onblur = function (e) {
				setTimeout(function() {
					// if was't click on popup list.
					scope.visible = false;
					scope.selectedChanged++;
					scope.$apply();
					return;
				}, 300 );
			};
			
			elementName.onfocus = function (e) {
				var target = angular.element( elementName );
				// Set Timeout
				$timeout.cancel(timeout);
				// Set Search String
				var vals = target.val();
				
				vals = ( vals ) ? vals : ( scope.ngModel && scope.recordModel.fieldName && scope.ngModel[scope.recordModel.fieldName] ) ? scope.ngModel[scope.recordModel.fieldName] : "";
				var search_string = vals.trim();
				scope.liveSearchQuery = search_string;
				scope.$apply();
				$timeout( function () {
					var results = [];
					scope.liveSearchCallback.call()
					.then( function ( dataArray ) {
						if ( dataArray ) {
							results = dataArray;
						}
						scope.visible = true;
					} )
					.finally( function() {
						scope.selectedIndex = -1;
						
						scope.results = results.filter( function( elem, pos ) {
							return results.indexOf( elem ) == pos;
						} );
						
					} );
				}, scope.liveSearchWaitTimeout || 100);
			};
			elementName.onkeyup = function (e) {
				if ( e.keyCode == 13 || e.keyCode == 37 || e.keyCode == 38 || e.keyCode == 39 || e.keyCode == 40 ) {
					return false;
				}
				var target = angular.element( elementName );
				// Set Timeout
				$timeout.cancel( timeout );
				// Set Search String
				var vals = target.val();
				vals = ( vals ) ? vals : ( scope.ngModel && scope.ngModel.name ) ? scope.name : "";
				var search_string = vals.trim();
				scope.liveSearchQuery = search_string;
				scope.$apply();
				timeout = $timeout(function () {
					var results = [];
					scope.liveSearchCallback.call( scope.ngModel.$$hashKey, scope.liveSearchQuery )
					.then( function ( dataArray ) {
						if ( dataArray ) {
							results = dataArray;//dataArray.slice( 0, ( scope.liveSearchMaxResultSize || 20 ) - 1 );
						}
						scope.visible = true;
					})
					.finally( function() {
						scope.selectedIndex = -1;
						scope.results = results.filter( function( elem, pos ) {
							return results.indexOf( elem ) == pos;
						});
					});
				}, scope.liveSearchWaitTimeout || 100);
			};
			
			var getPosition = function ( element ) {
				var xPosition = 0;
				var yPosition = 0;
				var scrollPosMC = $( "#" + scope.containerId ).scrollTop(),
					scrollPosW = $(window).scrollTop();
				while ( element && !element.classList.contains( "mav-modal-dialog" ) ) {
					
					xPosition += ( element.offsetLeft - element.scrollLeft + element.clientLeft );
					yPosition += ( element.offsetTop - element.scrollTop + element.clientTop );
					element = element.offsetParent;
				}
				if( getInternetExplorerVersion() > 0 ) {
					return { x: xPosition, y: yPosition - ( window.pageYOffset || document.body.scrollTop ) - scrollPosMC - scrollPosW };
				} else {
					return { x: xPosition, y: yPosition - scrollPosMC - scrollPosW  };
				}
			};
			function getInternetExplorerVersion() {
				// Returns the version of Internet Explorer or a -1
				// (indicating the use of another browser).
				var isChrome = !!window.chrome && !!window.chrome.webstore;
				if( isChrome ) {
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
			var itemTemplate = element.attr("live-search-item-template") || "{{result}}";
			var template =	"<ul ng-show='visible' " +
								"ng-style=\"{'top':top,'left':left,'width':width}\" " +
								"class='searchresultspopup'> " +
									"<li	ng-class=\"{ 'selected' : isSelected($index) }\" " +
									"		ng-click='select($index)' " +
									"		ng-repeat='result in results'>" + itemTemplate + " " +
									"</li>" +
							"</ul>";
			var searchPopup = $compile( template )( scope );
			/** FIND THE PARENT MODAL TO APPEND TO, OTHERWISE APPEND TO BODY **/
			var parentElement = document.getElementsByClassName( "mav-modal-dialog" )[0] || document.body; 
			parentElement.appendChild(searchPopup[0]);
		}
	};
} ] );