angular.module( "EditDDMDocument", ["ng"] )

.directive( "editDdmDocument", ["$compile", "$timeout", function ( $compile, $timeout ) {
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
		templateUrl:	"../img/kpodocextension/DigitalCatalog/XLSXUploader/directiveTemplates/editDDMDocumentDirective.html",
		link: function ( scope, element, attrs, controller ) {
			
			scope.isTask = false;
			scope.eHeight = 600;
			scope.eWidth = 500;
			scope.dataChanged = false;
			scope.directiveScope = scope;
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
			
			scope.modalDDMBlockContent = function( eHeight, eWidth ) {
				return {
					'height':'auto',
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			
			scope.dataChange = function() {
				scope.dataChanged = true;
				$timeout( () => scope.$apply(), 10 );
			};
			
			scope.save = function() {
				
				let row, leadsData={}, def ={};
				
				for ( row of scope.editableFields ) {
					if( row.def.column == "DisciplinesData" ) {
						
						if( !def[ "count" + row.valueDef.value ] ) {
							
							def[ "count" + row.valueDef.value ] = 1;
						} else {
							def[ "count" + row.valueDef.value ]++;
						}
						
						leadsData[ row.valueDef.id ] = {
							"id" : row.valueDef.id,
							"value" : row.valueDef.value
						};
					}
				}
				let dataForSave = {
					rows:[ $.extend( true, {}, scope.ddmDocument ) ]
				}
				for ( row of dataForSave.rows ) {
					for ( key of Object.keys( row ) ){
						row[ key ] = row[ key ].value;
					}
					delete row.$$hashKey
				}
				let resultData = {
					"data"	:	leadsData,
					"def"	:	def
				};
				dataForSave.rows[ 0 ].LeadsData = JSON.stringify( resultData );
				
				let data = $.extend( true, {}, dataForSave );
				switch ( scope.mode ) {
					
					case "edit":
						
						return scope.appScope.ddmController.updateDDMDocumentsData( scope.appScope.selectedDDMID, data )
						.then( function( res ) {
							if( res.ok ) {
								if( !res.data ) {
									return scope.messageScope.alert( "", "Data Successfully Saved.", "message" )
									.then( function() {
										scope.messageScope.close();
										scope.closeWindow();
										return true;
									} )
								} else {
									scope.messageScope.alert( "", "Data Saved with error. " + res.data, "warning" )
									/*.then( function() {
										
										scope.closeWindow();
										return ;
									} )*/
								}
							} else {
								throw new Error( res.errMsg );
							}
						} )/*
						.caught( function( err ) {
							scope.ok = false;
							$timeout( () => scope.messageScope.alert( "Message", err.message, "error" ), 10 );
						} )
						.finally( function() {
							$timeout( () => scope.$apply(), 10 );
						} );*/
					break;
					case "new":
						
						let selectedProjectName = _.find( scope.appScope.ddmListData.data, { ID : { value : scope.appScope.selectedDDMID } } ).ProjectName.value;
						let tableName = scope.appScope.xs.dependency.DictionaryTableName;
						let refTableName = scope.appScope.xs.dependency.RefTableName
						
						return scope.appScope.ddmController.createNewDDMDocument( scope.appScope.selectedDDMID, selectedProjectName, tableName, refTableName, data )
						.then( function( res ) {
							
							if( res.ok ) {
								
								if( !res.data ) {
									
									return scope.messageScope.alert( "", "Data Successfully Saved.", "message" )
									.then( function() {
										scope.messageScope.close();
										scope.closeWindow();
										return ;
									} )
								} else {
									
									throw new Error( "Data Saved with error. " + res.data, "warning" )
									.then( function() {
										
										//scope.closeWindow();
										return ;
									} )
								}
							} else {
								throw new Error( res.errMsg );
							}
						} )
						.caught( function( err ) {
							scope.ok = false;
							$timeout( () => scope.messageScope.alert( "Message", err.message, "error" ), 10 );
						} )
						.finally( function() {
							$timeout( () => scope.$apply(), 10 );
						} );
					break;
				}
			};
			
			scope.getTaskDisciplinesData = function( isTask ) {
				if( isTask ) {
					return scope.appScope.ddmController.getTaskDisciplinesData( scope.appScope.gv.WorkID, scope.appScope.gv.SubWorkID, scope.appScope.gv.TaskID )
				} else {
					return Promise.resolve( null )
				}
			};
			
			scope.show = function( hTxt, xs, ddmDocument, isTask, readonly, mode ) {
				
				scope.readonly = !!readonly;
				scope.mode = mode;
				scope.isTask = isTask;
				scope.dataChanged = false;
				scope.headerText = hTxt;
				scope.ok = true;
				scope.closed = false;
				scope.ddmDocument = $.extend( true, {}, ddmDocument );
				$( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );
				scope.compData = $.extend( true, [], xs.compliances );
				scope.editableFields = [];
				
				return scope.getTaskDisciplinesData( isTask )
				.then( function( ddata ) {
					
					if( !ddata.ok ) {
						scope.closeWindow();
						throw new Error( ddata.errMsg )
					}
					for( x of scope.compData ) {
						
						x.readonly = scope.isTask;
						if( x.isEditable ) {
							if( x.column == 'DocumentName' ) {
								scope.editableFields.push( {
									"def": x,
									"valueDef": scope.ddmDocument[ x.column ],
									"editType": "textArea"
								} );
							} else {
								scope.editableFields.push( {
									"def": x,
									"valueDef": scope.ddmDocument[ x.column ],
									"editType": "inputField"
								} );
							}
						}
					}
					
					if( ddata && ddata.data.length > 0 ) {
						for( d of ddata.data ) {
							let _value;
							for( d1 of scope.appScope.disciplineValues ) {
								if( scope.ddmDocument[ d.id ] &&  scope.ddmDocument[ d.id ].value == d1.value ) {
									_value = d1.id;
								}
							}
							scope.editableFields.push( {
								def: {
									column : "DisciplinesData",
									initialWidth : 300,
									isEditable : true,
									isRequired : true,
									name : d.name,
									readonly : !( scope.appScope.wfTaskData.fWFStatusButtons.length > 0 )
								},
								editType : "selectField",
								valuesData : scope.appScope.disciplineValues,
								valueDef : {
									edited : false,
									id : d.id,
									type : "text",
									value : _value
								}
							} );
						}
					}
					
					$timeout( () => scope.$apply(), 10 );
					return new Promise( function( resolve, reject ) {
						
						scope.$watch('closed', function() {
							if( scope.closed == true ){
							
								return resolve( { "ok" : scope.ok, "data" : { "changed" : scope.dataChanged } } );
							};
						} );
					} );
				} )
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
			});
		}
	}
} ] );