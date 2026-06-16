angular.module( "Directives", ["ng"] )
.directive('ngIf', function() {
	return {
		link: function( scope, element, attrs ) {
			if(scope.$eval(attrs.ngIf)) {
				// remove '<div ng-if...></div>'
				//element.replaceWith(element.children())
			} else {
				element.replaceWith('')
			}
		}
	}
})
.directive('maincontent', function ($window) {
	return function (scope, element) {
		scope.otFooterHeight = 265;
		var w = angular.element( $window );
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
			scope.style = function () {  
				 return {
					'width': ( newValue.w - 25 ),
					'height': ( newValue.h - scope.otFooterHeight ),
					'overflow-x': 'hidden',
					'overflow-y': 'auto'
				 };
			};
			/*
			scope.panelContainer = function () { 
				return {
					'display': 'flex',
					'display': '-ms-flexbox',
					'overflow-x':'auto',
					'flex-direction': 'row',
					'border': '1px solid silver',
					'height':scope.windowHeight - scope.otFooterHeight-30,
					
					'xtouch-action': 'none' 
				};
			};
			*/
			scope.leftPanel = function () {
				 return {
				 	'overflow-x': 'hidden',
					'overflow-y': 'auto',
				 	'min-height':100,
				 	'height': ( newValue.h - scope.otFooterHeight - 40 )
				 };
			};
			
			scope.rightPanel = function () { 
				return {
			   	 	'overflow-x': 'hidden',
					'overflow-y': 'auto',
			   	 	'min-height':100,
			   	 	'min-width':scope.otFooterHeight,
			   	 	'width': ( newValue.w - ( $("#templatesGrid").width() + $("#usersGrid").width() + 40 ) ),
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
					'width': ( newValue.w - ( $("#templatesGrid").width() + $("#usersGrid").width() + 40 ) ),
				};
			};
			scope.rightsBlocksContent = function () { 
				var rpanel = $('#panel-right'),
					rpH = rpanel.height();
				var	needH = Math.ceil( ( scope.windowHeight - scope.otFooterHeight ) ) - 30 - 30 + 10;
				return {
					'overflow-y':'auto',
					'overflow-x':'hidden',
					'min-height':'40px',
					'padding':'0px 0px 0px 0px', 
					'height':needH - 20 -90,
					'width': ( newValue.w - ( $("#templatesGrid").width() + $("#usersGrid").width() + 40 ) ),
				};
			};
			scope.leftBlocksContent = function () { 
				var rpanel = $('#panel-right'),
					rpH = rpanel.height();
				var	needH = Math.ceil( ( scope.windowHeight - scope.otFooterHeight ) ) - 40 - 30 - 10;
				return {
					'overflow-y':'auto',
					'overflow-x':'hidden',
					'min-height':'40px',
					'padding':'0px 0px 0px 0px', 
					'height':needH,
					'width': ( newValue.w - ( $("#templatesGrid").width() + $("#usersGrid").width() + 40 ) ),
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
.directive( "liveSearchSelect", ["$compile", "$timeout", function ( $compile, $timeout ) {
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
		template:	"<div>" +
					"	<div style='float:left;'><img src='{{selectedImg}}'/>&nbsp;<input type='hidden' ng-model='id'/></div>" +
					"	<input type='text' readonly ng-model='name' id='{{nameId}}' autocomplete='off' ng-disabled='blocked' placeholder='{{placeholder}}' ng-blur='blur' ng-style='{ width: width }'/>" +
					"	<div class='menuIcon' style='float:right;margin-left:4px;'><img src='/img/kponotifications/img/down.png' width='16' height='16' ng-click='collapse()'/></div>" +
					"</div>",
		link: function ( scope, element, attrs, controller ) {
			var timeout;
			if( scope.data && scope.data.length > 0 ){
				var obj = {};
				obj[ scope.recordFieldValue ] = scope.ngModel
				var row = _.find( scope.data, obj );
				if( row ) {
					scope.id = row[ scope.recordFieldValue ]
					scope.name = row[ scope.recordFieldName ]
					scope.selectedImg = row[ scope.recordFieldImg ]
				}
			}
			scope.results = scope.data;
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
					var name = item[scope.recordFieldName];
					var val = item[scope.recordFieldValue];
					var img = item[scope.recordFieldImg];
					scope.selectedImg = img;
					angular.element(elementName).val( name );
					angular.element(elementId).val( val );
					scope.ngModel = val;
					angular.element(elementId).focusout();
				}
			});

			scope.$watch( "visible", function( newValue, oldValue ) {
			 
				if(newValue === false) {
					return;
				}				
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
			
			elementName.onblur = function (e) {
				setTimeout(function() {
					// if was't click on popup list.
					scope.visible = false;
					scope.selectedChanged++;
					scope.$apply();
					return;
				}, 300 );
			};
			
			scope.collapse = function(){
				
				elementName.focus();
			}
			
			elementName.onfocus = function (e) {
				var target = angular.element( elementName );
				$timeout( function () {
					scope.results = scope.data;
					scope.visible = true;
					scope.selectedIndex = -1;
					scope.results = scope.results.filter( function( elem, pos ) {
						return scope.results.indexOf( elem ) == pos;
					} );
				}, scope.liveSearchWaitTimeout || 50);
			};
			
			var getPosition = function ( element ) {
				var xPosition = 20;
				var yPosition = 0;
				var scrollPosMC = $("#mCont").scrollTop(),
					scrollPosW = $(window).scrollTop();
				while ( element && !element.classList.contains( "modal-dialog" ) ) {
					xPosition += ( element.offsetLeft - element.scrollLeft + element.clientLeft );
					yPosition += ( element.offsetTop - element.scrollTop + element.clientTop );
					element = element.offsetParent;
				}
				if( getInternetExplorerVersion() > 0 ) {
					return { x: xPosition, y: yPosition - ( window.pageYOffset || document.body.scrollTop ) - scrollPosMC - scrollPosW };
				} else {
					return { x: xPosition, y: yPosition -  - scrollPosMC - scrollPosW  };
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
			var itemTemplate = element.attr("item-template") || "{{result}}";
			var template =	"<div ng-show='visible'>" +
							"<ul " +
								"ng-style=\"{'top':top,'left':left,'width':width, 'max-height':250, 'overflow-x': 'hidden', 'overflow-y': 'auto'}\" " +
								"class='searchresultspopup'> " +
									
									"<li	ng-class=\"{ 'selected' : isSelected($index) }\" " +
									"		ng-click='select( $index )' " +
									"		ng-repeat='result in results'>" + itemTemplate + " " +
									"</li>" +
							"</ul>" +
							"</div>";
			var searchPopup = $compile( template )( scope );
			/** FIND THE PARENT MODAL TO APPEND TO, OTHERWISE APPEND TO BODY **/
			var parentElement = document.getElementsByClassName( "modal-dialog" )[0] || document.body; 
			parentElement.appendChild(searchPopup[0]);

		}
	};
} ] )
.directive( "addNewRuleDialog", ["$compile", "$timeout", function ( $compile, $timeout ) {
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
		template:	"<div class='windowTemplate_block'> " +
					"	<div 	class='windowTemplate_block_content' " +
					"			id='{{id}}_content' " +
					"			ng-style='modalBlockContent(eHeight, eWidth)'>" +
					"		<div class='windowTemplate_block_header' id='{{id}}_header'>" +
					"			<table style='height:100%;'>" +
					"				<tr>" +
					"					<td style='width:100%' align='Left' class='popup_block_header_text'>" +
					"						&nbsp;&nbsp;<img width='16' height='16' src='{{headerSrc}}'/>&nbsp;&nbsp;<b>{{headerText}}</b>" +
					"					</td>" +
					"					<td>" +
					"						<div class='menuIcon'><img alt='' id='{{id}}_close' width='16' height='16' src='{{imgPrefix}}kponotifications/img/icon-close.png' style='margin-right:5px;'/></div>" +
					"					</td>" +
					"				</tr>" +
					"			</table>" +
					"		</div>" +
					"		<div class='windowTemplate_block_page' id='{{id}}__block_page' ng-style='modalPageContent(eHeight-60, eWidth)'>" +
					"			<br/>" +
					"			<table style='width:100%;'>" +
					"				<tr>" +
					"					<td style='width:150px;padding-left:5px;' align='left'> " +
					"						<b>" + gv.translates.ruleName + ":</b>" +
					"					</td>" +
					"					<td align='left' style='padding-right:8px;'>" +
					"						<input type='text'  ng-model='newRuleName' style='width:100%;'>" +
					"					</td>" +
					"				</tr>" +
					"				<tr>" +
					"					<td style='width:150px;padding-left:5px;' align='left'>" +
					"						<b>" + gv.translates.description + ":</b>" +
					"					</td>" +
					"					<td align='left' style='padding-right:10px;'>" +
					"						<textarea type='text' ng-model='newTemplateDescription'  style='width:100%;'></textarea>" +
					"					</td>" +
					"				</tr>" +
					"				<tr>" +
					"					<td style='width:150px;padding-left:5px;' align='left'>" +
					"						<b>" + gv.translates.singleSend + ":</b>" +
					"					</td>" +
					"					<td align='left' style='padding-right:10px;'>" +
					"						<input type='checkbox' ng-model='newSingleSend' ng-checked='newSingleSend' ng-change='cahngeSingleSend()'/>" +
					"					</td>" +
					"				</tr>" +
					"				<tr>" +
					"					<td style='width:150px;padding-left:5px;' align='left'>" +
					"						<b>" + gv.translates.isActive + ":</b>" +
					"					</td>" +
					"					<td align='left' style='padding-right:10px;'>" +
					"						<input type='checkbox' ng-model='newIsActive' ng-checked='newIsActive'/>" +
					"					</td>" +
					"				</tr>" +
					"				<tr>" +
					"					<td style='width:150px;padding-left:5px;' align='left'>" +
					"						<b>" + gv.translates.isUnsubscrible + ":</b>" +
					"					</td>" +
					"					<td align='left' style='padding-right:10px;'>" +
					"						<input type='checkbox' ng-model='newIsUnsubscrible' ng-checked='newIsUnsubscrible'/>" +
					"					</td>" +
					"				</tr>" +
					"				<tr>" +
					"					<td style='width:150px;padding-left:5px;' align='left'>" +
					"						<b>" + gv.translates.SendingEnable + ":</b>" +
					"					</td>" +
					"					<td align='left' style='padding-right:10px;'>" +
					"						<input type='checkbox' ng-model='newSendingEnable' ng-checked='newSendingEnable'/>" +
					"					</td>" +
					"				</tr>" +
					"				<tr>" +
					"					<td style='width:150px;;padding-left:5px;' align='left'>" +
					"						<b>" + gv.translates.UnsubscribleTemplate + ":</b>" +
					"					</td>" +
					"					<td align='left' style='padding-right:10px;'>" +
					"						<select " +
					"							ng-model='newUnsubscribleTemplate' " + 
					"							ng-options='t.TemplateID as t.Name for t in emailTemplates' " +  
					"							style='width:100%;' required> " +
					"							<option value=''>...</option> " +
					"						</select> " +
					"					</td>" +
					"				</tr>" +
					"				<tr>" +
					"					<td style='width:150px;;padding-left:5px;' align='left'>" +
					"						<b>" + gv.translates.messageTemplate + ":</b>" +
					"					</td>" +
					"					<td align='left' style='padding-right:10px;'>" +
					"						<select " +
					"							ng-model='newMessageTemplate' " + 
					"							ng-options='t.TemplateID as t.Name for t in emailTemplates' " +  
					"							style='width:100%;' required> " +
					"							<option value=''>...</option> " +
					"						</select> " +
					"					</td>" +
					"				</tr>" +
					"				<tr>" +
					"					<td style='width:150px;padding-left:5px;' align='left'> " +
					"						<b>" + gv.translates.fieldFrom + ":</b>" +
					"					</td>" +
					"					<td align='left' style='padding-right:8px;'>" +
					"						<input type='text'  ng-model='fieldFrom' style='width:100%;'>" +
					"					</td>" +
					"				</tr>" +
					"				<tr>" +
					"					<td style='width:150px;padding-left:5px;' align='left'> " +
					"						<b>" + gv.translates.isRecipientsNull + ":</b>" +
					"					</td>" +
					"					<td align='left' style='padding-right:8px;'>" +
					"						<input type='text'  ng-model='isRecipientsNull' style='width:100%;'>" +
					"					</td>" +
					"				</tr>" +
					"				<tr>" +
					"					<td style='width:150px;;padding-left:5px;' align='left'>" +
					"						<b>" + gv.translates.usedTags + ":</b>" +
					"					</td>" +
					"					<td align='left' style='padding-right:10px;'>" +
					"						<div style='overflow-x:hidden; overflow-y:auto; border-style: solid;border-width: 1px; border-color: lightgray; height:200px;'> " +	
					"							<table border='0'  cellspacing='1' cellpadding='0' style='width:100%;'> " +
					"								<thead  class='windowTemplate_block_header'>" +
					"									<tr>" +					
					"										<td style='width:100%;'>" +
					"											<b>" + gv.translates.aliace + ":</b>" +
					"										</td>" +
					"										<td>" +
					"											<div class='menuIcon'><img 	width='20' " + 
					"													height='20' " +
					"													ng-click='addAliace()' " + 
					"													title='{{$parent.gv.translates.addAliace}}' " +
					"													ng-src='{{addIcon}}'/></div>" + 
					"										</td>" +
					"									</tr>" +
					"								</thead>" +
					"								<tbody>" +
					"									<tr ng-repeat='a in aliaces'  valign='middle'>" +
					"										<td style='width:100%;'>" +
					"											<select " +
					"												ng-model='a.ID' " + 
					"												ng-options='t.ID as t.NickName for t in allAliaces' " +
					"												style='width:100%;' required> " +
					"												<option value=''>...</option> " +
					"											</select> " +
					"										<td>" +
					"											<div class='menuIcon'><img 	width='20' " + 
					"													height='20' " +
					"													ng-click='delAliace( a.ID )' " + 
					"													title='{{$parent.gv.translates.delAliace}}' " +
					"													ng-src='{{delIcon}}'/></div>" + 
					"										</td>" +
					"									</tr> " +
					"								</tbody>" +
					"							</table> " +
					"						</div> " +
					"					</td>" +
					"				</tr>" +
					"			</table>" +
					"		</div>" +
					"		<div class='windowTemplate_block_footer'>" +
					"			<table style='width:100%;height:100%'>" +
					"				<tr>" +
					"					<td align='right' style='padding-right:5px;'> " +
					"						<div class='menuIcon'><img 	width='20' " +
					"								height='20' " +
					"								id='{{id}}_save' " +
					"								src='{{saveSrc}}'/></div>" +
					"					</td>" +
					"				</tr>" +
					"			</table>" +
					"		</div>" +
					"	</div>" +
					"</div>",
		link: function ( scope, element, attrs, controller ) {
			scope.directiveScope = scope;
			scope.isEdit = false;
			scope.aliaces = [];
			scope.addIcon = scope.$parent.model.icons.addConditionIcon;
			scope.delIcon = scope.$parent.model.icons.delConditionIcon;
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
				setTimeout( function() { scope.$apply(); scope.$parent.$apply(); } );
			};
			scope.delAliace = function( id ) {
				_.remove( scope.aliaces, function( a ) {
					return a.ID == id;
				});
				setTimeout( function() { scope.$apply(); scope.$parent.$apply(); } );
			};
			scope.cahngeSingleSend = function(){
				if( scope.isEdit ) {
					scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);
					scope.$parent.model.cahngeSingleSend( scope.$parent.selectedRuleRow.id, scope.newSingleSend )
					.then( function( data ) {
						scope.$parent.modalScope.close();
						return true
					} )
					.caught( function( err ) {
						scope.messageScope.alert("",err.message,"error");
					} )
					.finally( function() {
						setTimeout( function() { scope.$apply(); } );
					} )
				}
			};
			scope.newRule = function() {
				scope.allAliaces = scope.$parent.aliaces;
				scope.isEdit = false;
				scope.headerText = scope.$parent.gv.translates.createNewRule;
				$( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeIn( 1 );
				return new Promise( function( resolve, reject ) {
					var dialog	= document.getElementById( scope.id );
					dialog.addEventListener( 'click', function handleButtonClicks( e ) {
						if ( e.target.tagName !== 'IMG' && e.target.tagName !== 'img' ) { return; }
						if ( e.target.id === scope.id.toString() + '_close' ) {
							dialog.removeEventListener( 'click', handleButtonClicks );
							scope.closeWindow();
							resolve( false );
						}
						if ( e.target.id === scope.id.toString() + '_save' ) {
							var ok = true, errMsg = '';
							if( !scope.newRuleName ){
								scope.messageScope.alert("",scope.$parent.gv.translates.nameIsNotFill,"error");
								return;
							};
							if( !scope.newTemplateDescription ){
								scope.messageScope.alert("",scope.$parent.gv.translates.descriptionIsNotFill,"error");
								return;
							};
							dialog.removeEventListener( 'click', handleButtonClicks );
							var i, aliaces = [];
							for( i = 0; i < scope.aliaces.length; i++ ){
								if (aliaces.indexOf(scope.aliaces[i].ID) == -1  && scope.aliaces[i].ID ) {
									 aliaces.push( scope.aliaces[i].ID );
								}
							}
							var ret = {
								description		:	scope.newTemplateDescription,
								name			:	scope.newRuleName,
								singleSend		:	scope.newSingleSend,
								isActive		:	scope.newIsActive,
								isUnsubscrible			:	scope.newIsUnsubscrible,
								EnableSend				: 	scope.newSendingEnable,
								messageTemplate			:	scope.newMessageTemplate,
								unsubscribleTemplate	:	scope.newUnsubscribleTemplate,
								fieldFrom		:	scope.fieldFrom,
								isRecipientsNull:	scope.isRecipientsNull,
								aliaces			:	'[' + aliaces.toString() + ']'
							};
							scope.closeWindow();
							resolve( ret );
						}
					} )
				} )
			};
			scope.editRule = function( data ) {
				scope.allAliaces = scope.$parent.aliaces;
				scope.isEdit = true;
				scope.headerText = scope.$parent.gv.translates.editNewRule;
				scope.newRuleName = data.name;
				scope.newTemplateDescription = data.description;
				scope.newSingleSend = data.singleSend;
				scope.newIsActive = data.isActive;
				scope.newIsUnsubscrible = data.isUnsubscrible
				scope.newSendingEnable = data.EnableSend;
				scope.newMessageTemplate = data.messageSend;
				scope.newUnsubscribleTemplate = data.unsubscribleTemplate;
				scope.fieldFrom = data.fieldFrom;
				scope.isRecipientsNull = data.isRecipientsNull;
				
				scope.aliaces = [];
				if( data.aliaces ){
					var i, aliaces = JSON.parse(data.aliaces);
					for( i = 0; i<aliaces.length; i++){
						if( aliaces[i] ) {
							scope.aliaces.push({"ID":aliaces[i]})
						}
					}
				}
				$( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeIn( 1 );
				return new Promise( function( resolve, reject ) {
					var dialog	= document.getElementById( scope.id );
					dialog.addEventListener( 'click', function handleButtonClicks( e ) {
						if ( e.target.tagName !== 'IMG' && e.target.tagName !== 'img' ) { return; }
						if ( e.target.id === scope.id.toString() + '_close' ) {
							dialog.removeEventListener( 'click', handleButtonClicks );
							scope.closeWindow();
							resolve( false );
							return;
						}
						if ( e.target.id === scope.id.toString() + '_save' ) {
							var ok = true, errMsg = '';
							
							if( !scope.newRuleName ){
								
								scope.messageScope.alert("",scope.$parent.gv.translates.nameIsNotFill,"error");
								return;
							};
							if( !scope.newTemplateDescription ){
								scope.messageScope.alert("",scope.$parent.gv.translates.descriptionIsNotFill,"error");
								return;
							};
							dialog.removeEventListener( 'click', handleButtonClicks );
							var i, aliaces = [];
							for( i = 0; i < scope.aliaces.length; i++ ){
								if (aliaces.indexOf(scope.aliaces[i].ID) == -1 && scope.aliaces[i].ID ) {
									 aliaces.push(scope.aliaces[i].ID);
								}
							}
							var ret = { 
								id				:data.id,
								description		:	scope.newTemplateDescription, 
								name			:	scope.newRuleName, 
								singleSend		:	scope.newSingleSend, 
								isActive		:	scope.newIsActive,
								isUnsubscrible	:	scope.newIsUnsubscrible,
								EnableSend		:	scope.newSendingEnable,
								messageTemplate	:	scope.newMessageTemplate,
								unsubscribleTemplate	:	scope.newUnsubscribleTemplate,
								fieldFrom		:	scope.fieldFrom,
								isRecipientsNull:	scope.isRecipientsNull,
								aliaces			:	'[' + aliaces.toString() + ']'
							};
							scope.closeWindow();
							resolve( ret );
						}
					} )
				} )
			};
			scope.closeWindow = function() {
				scope.error = null;
				scope.newRuleName = "";
				scope.newTemplateDescription = "";
				scope.newMessageTemplate = null;
				scope.newUnsubscribleTemplate = null;
				scope.newSingleSend = null;
				scope.newIsActive = null;
				scope.newIsUnsubscrible = null;
				scope.newSendingEnable = null;
				scope.fieldFrom = null;
				scope.isRecipientsNull = null;
				scope.aliaces = [];
				angular.element( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeOut( 1 );
			}
			angular.element( document ).ready( function() {
				$( "#" + scope.id + "_content" ).draggable( { handle:".popup_block_header_text" } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
 } ] )
 .directive( "attrinuteMappingDialog", ["$compile", "$timeout", function ( $compile, $timeout ) {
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
		template:	"<div class='windowTemplate_block'> " +
					"	<div 	class='windowTemplate_block_content' " +
					"			id='{{id}}_content' " +
					"			ng-style='modalBlockContent(eHeight, eWidth)'>" +
					"		<div class='windowTemplate_block_header' id='{{id}}_header'>" +
					"			<table style='height:100%;'>" +
					"				<tr>" +
					"					<td style='width:100%' align='Left' class='popup_block_header_text'>" +
					"						&nbsp;&nbsp;<img width='16' height='16' src='{{headerSrc}}'/>&nbsp;&nbsp;<b>{{headerText}}</b>" +
					"					</td>" +
					"					<td>" +
					"						<div class='menuIcon'><img alt='' id='{{id}}_close' width='16' height='16' src='{{imgPrefix}}kponotifications/img/icon-close.png' style='margin-right:5px;'/></div>" +
					"					</td>" +
					"				</tr>" +
					"			</table>" +
					"		</div>" +
					"		<div class='windowTemplate_block_page' id='{{id}}__block_page' ng-style='modalPageContent(eHeight-60, eWidth)'>" +
					"			<br/>" +
					"			<table style='width:100%;'>" +
					"				<thead>" +
					"					<tr>" +
					"						<td>" +
					"							<b>{{$parent.gv.translates.type}}</b>" +
					"						</td>" +
					"						<td colspan='2'>" +
					"							<b>{{$parent.gv.translates.category}}/{{$parent.gv.translates.attribute}}/{{$parent.gv.translates.service}}</b>" +
					"						</td>" +
					"						<td>" +	
					"							<b>{{$parent.gv.translates.aliace}}</b>" +	
					"						</td>" +
					"						<td align='right' style=''>" +
					"							<div class='menuIcon'><img 	width='20' " + 
					"									height='20' " +
					"									ng-click='addAliace()' " + 
					"									title='{{$parent.gv.translates.addAliace}}' " +
					"									ng-src='{{addConditionIcon}}'/></div>" +
					"						</td>" +
					"					</tr>" +
					"				</thead>" +
					"				<tbody>" +
					"					<tr ng-repeat='a in attrsAliaces'>" +
					"						<td> " +
					"							<select " +
					"								ng-model='a.AliaceType' " + 
					"								ng-options='t.AliaceType as t.name for t in availableAliacesTypes' " +  
					"								ng-change='changeAliaceType(a.$$hashKey )' " +
					"								style='width:150px;' required> " +
					"								<option value=''>...</option> " +
					"							</select> " +
					"						</td>" + 
					"						<td ng-if='a.AliaceType==\"attribute\"'> " +
					"							<select " +
					"								ng-model='a.CatID' " + 
					"								ng-options='t.DataID as t.Name for t in availableCategories' " +  
					"								ng-change='changeCategory(a.$$hashKey )' " +
					"								style='width:150px;' required> " +
					"								<option value=''>...</option> " +
					"							</select> " +
					"						</td>" + 					
					"						<td ng-if='a.AliaceType==\"attribute\"'>" +
					"							<select " +
					"								ng-model='a.AttrID' " + 
					"								ng-options='t.ID as t.DisplayName for t in a.aliasAttributes' " +  
					"								ng-change='changeAttribute(a.$$hashKey )' " +
					"								style='width:150px;' required> " +
					"								<option value=''>...</option> " +
					"							</select> " +
					"							<input type='hidden' ng-model='a.AttrType'>" +
					"						</td>" +
					"						<td colspan='2' ng-if='a.AliaceType==\"service\"'> " +
					"							<select " +
					"								ng-model='a.ServiceID' " + 
					"								ng-options='t.id as t.name for t in availableAliacesServices' " +
					"								style='width:312px;' required> " +
					"								<option value=''>...</option> " +
					"							</select> " +
					"						</td>" +
					"						<td colspan='2' ng-if='a.AliaceType!=\"service\" && a.AliaceType!=\"attribute\"'> " +
					"						</td>" +
					"						<td>" +
					"							<input type='text' ng-model='a.NickName' onkeypress='return (event.charCode >= 65 && event.charCode <= 90) || (event.charCode >= 97 && event.charCode <= 122) || (event.charCode >= 48 && event.charCode <= 57)' style='width:80px;' ng-change='changeAliace( a.$$hashKey )'/>" +
					"						</td>" +
					"						<td align='right'>" +
					"							<div class='menuIcon'><img 	width='20' " + 
					"									height='20' " +
					"									ng-click='delAliace(a.$$hashKey)' " + 
					"									title='{{tr.delAliace}}' " +
					"									ng-src='{{delConditionIcon}}'/></div>" +
					"						</td>" +
					"					</tr>" +
					"				</tbody>" +
					"			</table>" +
					"		</div>" +
					"		<div class='windowTemplate_block_footer'>" +
					"			<table style='width:100%;'>" +
					"				<tr>" +
					"					<td> " +
					"						<table style='width:100%;'> " +
					"						<tr> " +
					"							<td style='width:100%; color:#000000;' align='left'>&nbsp&nbsp total:&nbsp;&nbsp;<b>{{countRecords}}</b></td> " +
					"							<td ><div class='menuIcon'><img width='14' height='12' src='/img/kponotifications/img/2_left_20.png' ng-click='firstPage();'></div></td> " +
					"							<td ><div class='menuIcon'><img width='10' height='12' id='prevPage' src='/img/kponotifications/img/left_20.png' ng-click='prevPage();'></div></td> " +
					"							<td ><input size='3' readonly value='{{currentPage}}' style='text-align:center;'></input></span></td> " +
					"							<td ><input readonly value='{{pageOfStr}}' style='text-align:center;'></input></td> " +
					"							<td ><div class='menuIcon'><img width='10' height='12' src='/img/kponotifications/img/right_20.png' ng-click='nextPage();'></div></td> " + 
					"							<td ><div class='menuIcon'><img width='14' height='12' src='/img/kponotifications/img/2_right_20.png' ng-click='lastPage();'></div></td> " +
					"						</tr> " +
					"						</table> " +
					"					</td> " +
					"					<td align='right' style='padding-right:5px;'> " +
					"						<div class='menuIcon'><img 	width='20' " +
					"								height='20' " +
					"								id='{{id}}_save' " +
					"								title='{{$parent.gv.translates.save}}' " +
					"								src='{{saveSrc}}'/></div>" +
					"					</td>" +
					"				</tr>" +
					"			</table>" +
					"		</div>" +
					"	</div>" +
					"</div>",
		link: function ( scope, element, attrs, controller ) {
			scope.directiveScope = scope;
			scope.tr = {delAliace: scope.$parent.gv.translates.delAliace};
			scope.categoryCache = {};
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
				if( scope.attrsAliaces.length > 0 ){
					var i, item, saveBuf = [];
					for( i=0; i<scope.attrsAliaces.length; i++) {
						item = scope.attrsAliaces[i];
						if(	( item.CatID && item. AttrID && item.NickName && item.changed ) || 
							( item.ServiceID && item.NickName && item.changed ) ) {
							if( ( item.ServiceID && item.NickName && item.changed ) ) {
								delete  item.CatID;
								delete  item.AttrID;
							} else {
								delete  item.ServiceID;
							}
							saveBuf.push( item )
						}
					}
					if( saveBuf.length > 0 ) {
						return Promise.map( saveBuf, function( aliace ) {
							return scope.$parent.model.saveAliaceRow( aliace )
							.then( function( res ) {
								return res
							} )
						} ) 
						.then( function( res ) {
							res.data = scope.attrsAliaces;
							return res
						} )
						.caught( function( err ) {
							return  new Promise(function(done, reject){
								throw new Error(err.message);
							} )
						} )
					} else {
						return  new Promise(function(done, reject){
							throw new Error("No data to save.");
						} );
					}
				} else {
					return  new Promise(function(done, reject){
						throw new Error("No data to save.");
					} );
				}
			};
			scope.changeAttribute = function( key ){
				var row = _.find( scope.attrsAliaces, { "$$hashKey": key } );
				if( row ) {
					var attrRow = _.find( row.aliasAttributes, { "ID": row.AttrID } );
					if( attrRow ) {
						row.AttrType = attrRow.Type
					}
					row.changed = true;
				}
				setTimeout( function() { scope.$apply(); } );
			};
			scope.changeAliace = function( key ){
				var row = _.find( scope.attrsAliaces, { "$$hashKey": key } );
				if( row ) {
					row.changed = true;
				}
				setTimeout( function() { scope.$apply(); } );
			};
			scope.changeAliaceType = function( key ) {
				var row = _.find( scope.attrsAliaces, { "$$hashKey": key } );
				if( row ) {
					row.changed = true;
					row.CatID = null;
					row.AttrID = null;
					row.ServiceID = null;
				}
				setTimeout( function() { scope.$apply(); } );
			};
			scope.changeCategory = function( key ) {
				var row = _.find( scope.attrsAliaces, { "$$hashKey": key } );
				if( row ) {
					row.changed = true;
					if( !scope.categoryCache[ row.CatID.toString() ] ) {
						scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);
						return scope.$parent.model.getAttrsOfCategories( row.CatID ) 
						.then( function( res ) {
							scope.categoryCache[ row.CatID.toString() ] = res.value;
							row.aliasAttributes = res.value;
							scope.$parent.modalScope.close();
						} )
						.caught( function( err ) {
							scope.$parent.modalScope.alert( "Error", err.message, "error");
						} )
						.finally( function() {
							setTimeout( function() { scope.$apply(); } );
						} )
					} else {
						row.aliasAttributes = scope.categoryCache[ row.CatID.toString() ];
					}
				}
			};
			scope.addAliace = function(){
				scope.attrsAliaces.unshift( {
					ID:0,
					CatID:null,
					AttrID:null,
					NickName:null,
					changed:false
				} );
			};
			scope.delAliace = function( key ) {
				var row = _.find( scope.attrsAliaces, { "$$hashKey": key } );
				if( row ) {
					scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);	
					scope.$parent.model.delAliace( row.ID )
					.then( function( res ) {
						 _.remove( scope.attrsAliaces, function( a ) {
						  return a.$$hashKey == key;
						});
						return scope.rebuldCurrentPage()
						.then( function( res ) {
							scope.$parent.aliaces = scope.attrsAliaces; 
							scope.$parent.modalScope.close();
						} )
					} )
					.caught( function( err ) {
						scope.$parent.modalScope.alert( "Error", err.message, "error");
					} )
					.finally( function() {
						setTimeout( function() { scope.$apply(); } );
					} )
				}
			};
			scope.rebuldCurrentPage = function(){
				return scope.getAllAttrsAliaces( scope.currentPage, 20 )
				.then( function( sum ) {
					scope.attrsAliaces = sum;
					return true;
				} )
				.finally( function() {
					setTimeout( function() { scope.$apply(); } );
				} )	
			};
			scope.prevPage = function(){
				if( scope.currentPage > 1 ){
					scope.currentPage = scope.currentPage - 1;
					scope.rebuldCurrentPage()
				}
			};
			
			scope.nextPage = function(){
				if( scope.currentPage < scope.pageCount ){
					scope.currentPage = scope.currentPage + 1;
					scope.rebuldCurrentPage()
				}
			};
			
			scope.firstPage = function(){
				if( scope.currentPage != 1 ){
					scope.currentPage = 1;
					scope.rebuldCurrentPage()
				}
			};
			
			scope.lastPage = function(){
				if( scope.currentPage != scope.pageCount ){
					scope.currentPage = scope.pageCount;
					scope.rebuldCurrentPage()
				}
			};
			
			scope.getAllAttrsAliaces = function( currentPage, countRecordOnPage){
				return scope.$parent.model.getAllAttrsAliaces( currentPage, countRecordOnPage )
				.then( function( data ) {
					scope.countRecords = data.totalCount;
					scope.currentPage = data.currentPage;
					scope.pageCount = data.pageCount;
					scope.pageOfStr = data.currentPage + "/" + data.pageCount;
					scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);
					
					return Promise.map( data.rowData, function( d ) {
						d['aliasAttributes'] = [];
						if( d.AliaceType == 'attribute' ) {
							if( !scope.categoryCache[ d.CatID.toString() ] ) {
								return scope.$parent.model.getAttrsOfCategories( d.CatID ) 
								.then( function( res ) {
									scope.categoryCache[ d.CatID.toString() ] = res.value;
									d.aliasAttributes = res.value;
									return d
								} )
							} else {
								d.aliasAttributes = scope.categoryCache[ d.CatID.toString() ];
								return d
							}
						} else {
							d.ServiceID = parseInt( d.ServiceID );
							return d
						}
					} )
					.then( function( sum ) {
						scope.$parent.modalScope.close();
						return sum
					} )
				} )
			};
			
			scope.show = function() {
				scope.init();
				return scope.getAllAttrsAliaces( 1, 20 )
				.then( function( sum ) {
					scope.attrsAliaces = sum;
					setTimeout( function() { scope.$apply(); } );
					$( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeIn( 1 );
					return new Promise( function( resolve, reject ) {
						var dialog	= document.getElementById( scope.id );
						dialog.addEventListener( 'click', function handleButtonClicks( e ) {
							if ( e.target.tagName !== 'IMG' && e.target.tagName !== 'img' ) { return; }
							if ( e.target.id === scope.id.toString() + '_close' ) {
								
								dialog.removeEventListener( 'click', handleButtonClicks );
								scope.closeWindow();
								resolve( false );
								return;
							}
							if ( e.target.id === scope.id.toString() + '_save' ) {
								var ok = true, errMsg = '';
								scope.$parent.modalScope.loading(scope.$parent.gv.translates.waitingXLATEMsg);
								return scope.saveAliaces()
								.then( function( res ) {
									var ret = {
											ok:true,
											data:res.data
									};
									dialog.removeEventListener( 'click', handleButtonClicks );
									scope.$parent.modalScope.close();
									scope.closeWindow();
									resolve( ret );
								} )	
								.caught( function( err ) {
									scope.$parent.modalScope.alert( "Error", err.message, "error");
								} )
							}
						} )
					} )
				} )
				.caught( function( err ) {
					scope.$parent.modalScope.alert( "Error", err.message, "error");
				} )	
				.finally( function() {
					setTimeout( function() { scope.$apply(); } );
				} )
			};
			scope.closeWindow = function() {
				scope.error = null;
				scope.newRuleName = "";
				scope.newTemplateDescription = "";
				angular.element( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeOut( 1 );
			}
			angular.element( document ).ready( function() {
				$( "#" + scope.id + "_content" ).draggable( { handle:".popup_block_header_text" } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
 } ] )