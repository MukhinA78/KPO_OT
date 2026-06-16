angular.module( "Schedulers", ["ng"] )
.directive( "schedulerDialog", ["$compile", "$timeout", function ( $compile, $timeout ) {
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
		templateUrl:	"../img/kponotifications/main/directiveTemplates/schedulerDialog.html",
		link: function ( scope, element, attrs, controller ) {
			scope.directiveScope = scope;
			scope.getEmptyModel = function(){
				return {
					agentEnabled: false,
					agentID:null,
					agentName:"",
					DMask: new Array(7),
					HMask: new Array(24),
					MMask: new Array(12)
				}
			};
			scope.model = scope.getEmptyModel();
			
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
			scope.saveFunc = function() {
				var objData = {
					AgentID : scope.model.agentID,
					Enabled : (scope.model.agentEnabled)?1:0,
					UserID : 1000,
					AgentName : scope.model.agentName,
					DayMask : scope.globalModel.crackMask( scope.model.DMask ).mask,
					HourMask : scope.globalModel.crackMask(scope.model.HMask ).mask,
					MinuteMask : scope.globalModel.crackMask(scope.model.MMask ).mask
				};
				scope.modalScope.loading( scope.$parent.gv.translates.waiting );
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix	+ "/api/v1/kponotificationsrules/saveAgent",
					data : objData,
					headers: {
						OTCSticket : decodeURIComponent( $.cookie('LLCookie'))
					}
				} ) )
				.then( function( res ){
					if( res.ok ){
						scope.modalScope.alert("", scope.$parent.gv.translates.successfullySaved, "message");
					} else {
						throw new Error( res.errMsg );
					}
				} )
				.caught( function( err ) {
					scope.modalScope.alert(scope.$parent.gv.translates.errorXLATEMsg, err.message, "error");
				} )
			};
			scope.startSelectedFunc = function(){
				var selectedRow = scope.$parent.selectedRuleRow;
				if( !selectedRow ){
					scope.modalScope.alert(scope.$parent.gv.translates.errorXLATEMsg, scope.$parent.gv.translates.ruleIsNotSelected, "error");
					return;
				}
				scope.modalScope.confirm('', scope.$parent.gv.translates.runOnlySelectedRule, "quest")
				.then( function( go ) {
					if( go ) {
						scope.modalScope.loading( scope.$parent.gv.translates.waiting );
						return Promise.resolve( $.ajax( {
							type: "GET",
							url: gv.urlPrefix	+ "/api/v1/kponotificationsrules/startAgent/" + scope.model.agentID + "/" + scope.$parent.selectedRuleRow.id,
							headers: {
								OTCSticket : decodeURIComponent( $.cookie('LLCookie') )
							}
						} ) )
						.then( function( res ){
							if( res.ok ){
								scope.modalScope.alert("", "OK", "message");
							} else {
								throw new Error( res.errMsg );
							}
						} )
						.caught( function( err ) {
							scope.modalScope.alert(scope.$parent.gv.translates.errorXLATEMsg, err.message, "error");
						} )
					}
				} ) 
			};
			scope.startFunc = function() {
				scope.modalScope.confirm('', scope.$parent.gv.translates.runAllRules, "quest")
				.then( function( go ) {
					if( go ) {
						scope.modalScope.loading( scope.$parent.gv.translates.waiting );
						return Promise.resolve( $.ajax( {
							type: "GET",
							url: gv.urlPrefix	+ "/api/v1/kponotificationsrules/startAgent/" + scope.model.agentID,
							headers: {
								OTCSticket : decodeURIComponent( $.cookie('LLCookie'))
							}
						} ) )
						.then( function( res ) {
							if( res.ok ){
								scope.modalScope.alert("", "OK", "message");
							} else {
								throw new Error( res.errMsg );
							}
						} )
						.caught( function( err ) {
							scope.modalScope.alert(scope.$parent.gv.translates.errorXLATEMsg, err.message, "error");
						} )
					}
				} ) 
			};
			scope.show = function( hTxt, agentID, agentName, model ) {
				scope.globalModel = model;
				scope.model = scope.getEmptyModel();
				scope.model.agentID = agentID;
				scope.model.agentName = agentName;
				scope.headerText = hTxt;
				$( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );
				scope.modalScope.loading( scope.$parent.gv.translates.waiting );
				return Promise.resolve( $.ajax( {
					type: "GET",
					url: gv.urlPrefix + "/api/v1/kponotificationsrules/getSchedule/" + agentID + "/1000/" + agentName,
					headers: {
						OTCSticket: decodeURIComponent( $.cookie('LLCookie'))
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						scope.modalScope.close();
						// Set default masks value
						scope.model.DMask = model.makeMask( 7, res.DayMask );
						scope.model.HMask = model.makeMask( 24, res.HourMask );
						scope.model.MMask = model.makeMask( 12, res.MinuteMask );
						scope.model.agentEnabled = (res.Enabled)?1:0;
						setTimeout( function() { scope.$apply(); } );
						return new Promise( function( resolve, reject ) {
							var dialog	= document.getElementById( scope.id );
							dialog.addEventListener( 'click', function handleButtonClicks( e ) {
								if ( e.target.tagName !== 'IMG' && e.target.tagName !== 'img' ) { return; }
								if ( e.target.id === scope.id.toString() + '_close' ) {
									dialog.removeEventListener( 'click', handleButtonClicks );
									scope.closeWindow();
									resolve( false );
								}
							} )
						} )
					} else {
						throw new Error( res.errMsg );
					}
				} )
				.caught( function( err ) {
					scope.modalScope.alert( scope.$parent.gv.translates.errorXLATEMsg, (err.message)?err.message:err.statusText, "error" );
				} )
			};
			scope.closeWindow = function() {
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
			}
			angular.element( document ).ready( function() {
				$( '#' + scope.id + '_content' ).draggable( { handle:'.popup_block_header_text' } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
} ] );