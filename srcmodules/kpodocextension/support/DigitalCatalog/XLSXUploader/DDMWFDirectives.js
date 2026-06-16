angular.module( "DDMWF", ["ng"] )

.directive( "startDdmWindow", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			imgPrefix:"@",
			headerText:"@",
			headerSrc:"@",
			messageScope:"=",
			directiveScope:"=",
			appScope:'=?'
		},
		editableFields:	[],
		templateUrl:	"../img/kpodocextension/DigitalCatalog/XLSXUploader/directiveTemplates/startDDMDirective.html",
		link: function ( scope, element, attrs, controller ) {
			
			scope.eHeight = 345;
			scope.eWidth = 500;
			scope.dataChanged = false;
			scope.directiveScope = scope;
			scope.disciplines = [];
			scope.data = {
				selectAll:false,
				selectedDisciplieExist:false,
				disciplines:[]
			}
			
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			
			scope.modalBlockContent = function( eHeight, eWidth ) {
				
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			
			scope.selectAll = function() {
				$timeout( () => {
					for( d of scope.data.disciplines ){
						if( scope.data.selectAll ) {
							d.selected = true;
							scope.data.selectedDisciplieExist = true;
						} else {
							d.selected = false;
							scope.data.selectedDisciplieExist = false;
						}
					}
					$timeout( () => scope.$apply(), 10 );
				}, 10 );
			};
			
			scope.selectRow = function() {
				scope.data.selectedDisciplieExist = false;
				$timeout( () => {
					for( d of scope.data.disciplines ) {
						if( d.selected ) {
							scope.data.selectedDisciplieExist = true;
							break
						}
					}
					$timeout( () => scope.$apply(), 10 );
				}, 10 );
			};
			
			scope.startDDMWF = function() {
				
				let data = [];
				for( d of scope.data.disciplines ) {
					if( d.selected ) {
						data.push( d.id );
					}
				}
				
				let ctrlWfName = scope.appScope.directivesScopes.ddmListScope.selectedRow.fullname.value;
				let ddmID = scope.appScope.selectedDDMID;
				
				scope.messageScope.loading( "Please wait." );
				return scope.appScope.wfController.startWF( data, ctrlWfName, ddmID )
				.then( function( res ) {
					
					scope.messageScope.close();
					if( !res.ok ){
						throw new Error( res.errMsg )
					}
					else {
						scope.closeWindow();
						return Promise.resolve( true )
					}
				} )
				.caught( function( err ) {
					$timeout( () => scope.messageScope.alert( "Message", err.message, "error" ), 10 );
				} )
				.finally( function() {
					$timeout( () => scope.$apply(), 10 );
				} );
			};
			
			scope.show = function( hTxt, app ) {
				
				scope.headerText = hTxt;
				scope.ok = true;
				scope.closed = false;
				scope.data.selectAll = false;
				$( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );
				return app.ddmController.getDisciplinesList()
				.then( function( data ) {
					
					scope.data.disciplines = data;
					$timeout( () => scope.$apply(), 10 );
					return new Promise( function( resolve, reject ) {
						
						scope.$watch( 'closed', function() {
							
							if( scope.closed == true ){
							
								return resolve( { "ok" : scope.ok, "data" : { "changed" : scope.dataChanged } } );
							};
						} );
					} );
				} )
				.caught( function( err ) {
					$timeout( () => scope.messageScope.alert( "Message", err.message, "error" ), 10 );
				} )
				.finally( function() {
					$timeout( () => scope.$apply(), 10 );
				} );
			};
			
			scope.closeWindow = function() {
				scope.closed = true;
				$timeout( () => {
					
					angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
					if( scope.eventInterval ){
						window.clearInterval( scope.eventInterval );
					}
				}, 10 );
			};
			angular.element( document ).ready( function() {
				$( '#' + scope.id + '_content' ).draggable( { handle:'.popup_block_header_text' } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			} );
		}
	}
} ] )

.directive( "ddmTasksListWindow", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			imgPrefix:"@",
			headerText:"@",
			headerSrc:"@",
			messageScope:"=",
			directiveScope:"=",
			appScope:'=?'
		},
		editableFields:	[],
		templateUrl:	"../img/kpodocextension/DigitalCatalog/XLSXUploader/directiveTemplates/startFillDDMDirective.html",
		link: function ( scope, element, attrs, controller ) {
			
			scope.eHeight = 345;
			scope.eWidth = 500;
			scope.dataChanged = false;
			scope.directiveScope = scope;
			scope.disciplines = [];
			scope.data = {
				selectAll:false,
				selectedDisciplieExist:false,
				disciplines:[]
			}
			
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			
			scope.modalBlockContent = function( eHeight, eWidth ) {
				
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			
			scope.selectAll = function() {
				$timeout( () => {
					for( d of scope.data.disciplines ){
						if( scope.data.selectAll ) {
							d.selected = true;
							scope.data.selectedDisciplieExist = true;
						} else {
							d.selected = false;
							scope.data.selectedDisciplieExist = false;
						}
					}
					$timeout( () => scope.$apply(), 10 );
				}, 10 );
			};
			
			scope.selectRow = function() {
				scope.data.selectedDisciplieExist = false;
				$timeout( () => {
					for( d of scope.data.disciplines ) {
						if( d.selected ) {
							scope.data.selectedDisciplieExist = true;
							break
						}
					}
					$timeout( () => scope.$apply(), 10 );
				}, 10 );
			};
			
			scope.startDDMWF = function() {
				
				let data = [];
				for( d of scope.data.disciplines ) {
					if( d.selected ) {
						data.push( d.id );
					}
				}
				
				let ctrlWfName = scope.appScope.directivesScopes.ddmListScope.selectedRow.fullname.value;
				let ddmID = scope.appScope.selectedDDMID;
				
				scope.messageScope.loading( "Please wait." );
				return scope.appScope.wfController.startWF( data, ctrlWfName, ddmID )
				.then( function( res ) {
					
					scope.messageScope.close();
					if( !res.ok ){
						throw new Error( res.errMsg )
					}
					else {
						scope.closeWindow();
						return Promise.resolve( true )
					}
				} )
				.caught( function( err ) {
					$timeout( () => scope.messageScope.alert( "Message", err.message, "error" ), 10 );
				} )
				.finally( function() {
					$timeout( () => scope.$apply(), 10 );
				} );
			};
			
			scope.goToTask = function( key ) {
				let taskRow = _.find( scope.data.tasks, { "$$hashKey" : key } );
				if( taskRow ) {
					window.location = window.location + "&WorkID=" + taskRow.WorkID + "&SubWorkID=" + taskRow.SubWorkID + "&TaskID=" + taskRow.TaskID;
				}
			};
			
			scope.show = function( hTxt, app ) {
				
				scope.headerText = hTxt;
				scope.ok = true;
				scope.closed = false;
				scope.data.selectAll = false;
				$( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );
				
				let ddmID = scope.appScope.selectedDDMID;
				
				return app.ddmController.getTasksList( ddmID )
				.then( function( data ) {
					
					scope.data.tasks = data;
					$timeout( () => scope.$apply(), 10 );
					
					return new Promise( function( resolve, reject ) {
						
						scope.$watch( 'closed', function() {
							
							if( scope.closed == true ) {
								
								return resolve( { "ok" : scope.ok, "data" : { "changed" : scope.dataChanged } } );
							};
						} );
					} );
				} )
				.caught( function( err ) {
					$timeout( () => scope.messageScope.alert( "Message", err.message, "error" ), 10 );
				} )
				.finally( function() {
					$timeout( () => scope.$apply(), 10 );
				} );
			};
			
			scope.closeWindow = function() {
				scope.closed = true;
				$timeout( () => {
					
					angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
					if( scope.eventInterval ){
						window.clearInterval( scope.eventInterval );
					}
				}, 10 );
			};
			angular.element( document ).ready( function() {
				$( '#' + scope.id + '_content' ).draggable( { handle:'.popup_block_header_text' } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			} );
		}
	}
} ] );
/*
.directive( "editTaskComment", ["$compile", "$timeout", function ( $compile, $timeout ) {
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
		templateUrl:	"../img/kpodocextension/DigitalCatalog/XLSXUploader/directiveTemplates/editTaskComment.html",
		link: function ( scope, element, attrs, controller ) {
			
			scope.eHeight = 600;
			scope.eWidth = 1200;
			scope.uploadDisabled = true;
			scope.directiveScope = scope;
			scope.moment = moment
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
			
			scope.show = function( hTxt, text, history ) {
				scope.headerText = hTxt;
				scope.text = text;
				scope.isShow = true;
				scope.history = history;
				var dialog	= document.getElementById( scope.id + "_content" );
				$( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );	
				return new Promise( function( resolve, reject ) {
					
					scope.eventInterval = window.setInterval( function() {
						if( !scope.isShow ) {
							angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
							window.clearInterval( scope.eventInterval );
							scope.eventInterval = null;
							$timeout(function() {
								scope.$apply();
							});
							return resolve( { "ok":scope.action, "data": scope.text } );
						}
					}, 300 );
				} );
			};
			scope.closeWindow = function() {
				scope.action = false;
				scope.isShow = false;
			};
			scope.save = function() {
				scope.action = true;
				scope.isShow = false;
			};
			angular.element( document ).ready( function() {
				$( '#' + scope.id + '_content' ).draggable( { handle:'.popup_block_header_text' } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
} ] )*/