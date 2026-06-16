angular.module( "Directives", ["ng"] )
.directive('maincontent', function ($window) {
	return function ( scope, element ) {
		var w = angular.element($window);
		scope.getWindowDimensions = function() {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch(scope.getWindowDimensions, function ( newValue, oldValue ) {
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.style = function () {
				return {
					'width': '100%',
					'height': ( newValue.h - 270 )
				};
			};
			scope.styleFilters = function () {
				return {
					'width': newValue.w - 50,
					'height': 70
				};
			};
			scope.styleTable = function () {
				scope.tableHeight = ( newValue.h - 270 )// - 140
				return {
					'width': newValue.w - 50,
					'height': scope.tableHeight - 30
				};
			};
			scope.styleFooter = function () {
				return {
					'width': newValue.w - 50
					//,'height': 30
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
} )
.directive( "confirmDialog", ["$compile", "$timeout", "$interval", function ( $compile, $timeout, $interval ) {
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
		templateUrl :	"../img/kpopostpreaward/start/templates/confirmDialog.html",
		
		link: function ( scope, element, attrs, controller ) {
			
			scope.directiveScope = scope;
			scope.feedbackName = "Feedback - ";
			scope.uMID = -1;
			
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
			
			scope.show = function( newName, type, uManagers, dUsers, uMID ) {
				scope.feedbackName = newName;
				scope.type = type;
				scope.uManagers = uManagers;
				scope.dUsers = dUsers;
				scope.u = { uMID: ( uMID ) ? uMID : -1, DeputyUMID: -1 };
				scope.DeligateTo = null;
				scope.DeligateFrom = null;
				scope.initInterval = $interval( () => { 
					if( $("#" + scope.id + "_DeputyUMID" ) ) {
						$interval.cancel( scope.initInterval );
					}
					scope.DeligateTo = null;
					scope.DeligateFrom = null;
					scope.u = { uMID: ( uMID ) ? uMID : -1, DeputyUMID: -1 };
					$("#" + scope.id + "_DeputyUMID").prop("selectedIndex", -1);
					//$("#" + scope.id + "_uMID").prop("selectedIndex", -1);
					$("#" + scope.id + "_DeligateFrom").val( null );
					$("#" + scope.id + "_DeligateTo").val( null );
					$("#" + scope.id + "_DeligateFrom").datetimepicker( {
						step: 15,
						format: 'Y-m-d H:i:s',
						formatTime: 'H:i:s',
						formatDate: 'Y-m-d',
						timepicker:true,
						weeks:false,
						onChangeDateTime:function () {
							scope.DeligateFrom = [ moment( this.getValue()).format("Y-MM-DD HH:mm:ss") ];
						}
					} );
					$("#" + scope.id + "_DeligateTo").datetimepicker( {
						step: 15,
						format: 'Y-m-d H:i:s',
						formatTime: 'H:i:s',
						formatDate: 'Y-m-d',
						timepicker:true,
						weeks:false,
						onChangeDateTime:function () {
							scope.DeligateTo = [ moment( this.getValue()).format("Y-MM-DD HH:mm:ss") ];
						}
					} ); 
				}, 100 );
				$( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeIn( 1 );
				return new Promise( function( resolve, reject ) {
					$timeout( function(){
						scope.w = scope.$watch( "action", function() {
							
							if( scope.action != null ) {
								if( scope.action == "cancel" ) {
									scope.action = null;
									scope.w();
									resolve( {"ok": false } )
								}
								if( scope.action == "create" ) {
									scope.action = null;
									scope.w();
									resolve( {
										"ok" : true, 
										"name" : scope.feedbackName,
										"uMID" : scope.u.uMID,
										"DeputyUMID" : scope.u.DeputyUMID,
										"DeligateFrom" : ( scope.DeligateFrom ) ? scope.DeligateFrom[0] : null,
										"DeligateTo" : ( scope.DeligateTo ) ? scope.DeligateTo[0] : null } )
								} else {
									scope.w();
									resolve( {"ok": false } )
								}
							}
						} );
					} )
				} )
				.caught( function( err ) {
					scope.$parent.modalScope.alert( "Error", err.message, "error" );
				} )	
				.finally( function() {
					setTimeout( function() { scope.$apply(); } );
				} )
			};
			scope.changeManager = function( u ) {
				scope.u.uMID = u;
			};
			
			scope.changeDManager = function( u ) {
				scope.u.DeputyUMID = u;
			};
			
			scope.create = function() {
				scope.action = "create"
				angular.element( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeOut( 1 );
			}
			
			scope.closeWindow = function() {
				scope.action = "cancel";
				scope.u = { uMID: -1, DeputyUMID: -1 };
				scope.DeligateTo = null;
				scope.DeligateFrom = null;
				scope.uMID = -1;
				scope.DeputyUMID = -1;
				angular.element( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeOut( 1 );
				setTimeout( function() { scope.$apply(); } );
			}
			
			angular.element( document ).ready( function() {
				$( "#" + scope.id + "_content" ).draggable( { handle:".popup_block_header_text" } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
 } ] );