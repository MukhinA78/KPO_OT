app.controller( 'mainCtrl', function( $scope, $timeout, $controller, $window, Model, DdmController, WFController ) {
	var scopeBody = {
		nodeID : gv.nodeID,
		gv : gv,
		xs : {},
		isAdmin : gv.isAdmin,
		urlPrefix: gv.urlPrefix,
		imgPrefix: gv.imgPrefix,
		filesList:[],
		model : new Model(),
		ddmController : new DdmController(),
		wfController : new WFController(),
		prevEnabled : false,
		nextEnabled : false,
		dirty : false,
		leftPanelWidth : 800,
		leftPanelOldWidth: 0,
		directivesScopes:{},
		wfTaskData: null,
		disciplineValues: [],
		lightingsRules:[],
		subDisciplines:[],
		moment:moment,
		dirty:false,
		getUGDisciplines: "getUGDisciplines",
		disResposibleUsers: [],
		disciplineUsersAssigned: false,
		disciplineUsersSaved:false,
		
		refreshPage:  function() {
			$scope.init();
		},
		
		resizeLeft: function() {
			
			var lp = $("#panel-left");
			if( lp.width() > $scope.windowWidth - 30 ) {
				lp.css( "width", $scope.leftPanelOldWidth + "px" );
				jQ.cookie( "dc_leftPanelWidth", $scope.leftPanelOldWidth );
				return
			}
			if( lp.width() < $scope.windowWidth - 30 &&
				lp.width() > 10 
				) {
				$scope.leftPanelOldWidth = lp.width();
				jQ.cookie( "dc_leftPanelWidth", 0 );
				lp.css( "width", "0px" );
				return
			}
			lp.css( "width", $scope.leftPanelOldWidth + "px" );
			jQ.cookie( "dc_leftPanelWidth", $scope.leftPanelOldWidth );
		},
		
		changeDisciplineUser: function() {
			$scope.disciplineUsersSaved = false;
			$scope.disciplineUsersAssigned = false;
			for( d of $scope.subDisciplines ) {
				for( u of d.users ) {
					if( u.data.values[ 0 ] ) {
						$scope.disciplineUsersAssigned = true;
						break;
					}
				}
				if( !$scope.disciplineUsersAssigned ) {
					break;
				}
			}
			$timeout( () => $scope.$apply(), 10 );
		},
		resizeRight: function(){
			var lp = $("#panel-left");
			if( lp.width() <= 30 ) {
				lp.css( "width", $scope.leftPanelOldWidth + "px" );
				jQ.cookie( "dc_leftPanelWidth", $scope.leftPanelOldWidth );
				return
			}
			if( lp.width() <= $scope.windowWidth - 30 ) {
				$scope.leftPanelOldWidth = lp.width();
				lp.css( "width", $scope.windowWidth + "px" );
				jQ.cookie( "dc_leftPanelWidth",  $scope.windowWidth );
				return
			}
			lp.css( "width", $scope.leftPanelOldWidth + "px" );
			jQ.cookie( "dc_leftPanelWidth", $scope.leftPanelOldWidth );
		},
		
		addNewDocument : function() {
			
			let head = "Create New Document";
			
			let data = $.extend( true, [], $scope.xs.compliances );
			let doc = {};
			for( x of data ) {
				
				if( x.isEditable ) {
					
					doc[ x.column ]={ "value" : "" };
				}
			}
			
			return $scope.editDdmDocumentDialog.show( head, $scope.xs, doc, $scope.gv.isTask, false, "new" )
			.then( function( res ) {
				if( !res ){
					return
				}
				if( res.ok ) {
					
					return $scope.selectDDM( $scope.selectedDDMID )
				};
			} )
			.caught( function( err ) {
				$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 10 );
			} )
			.finally( function() {
				$timeout( () => $scope.$apply(), 10 );
			} );
		},
		
		changeDocument : function() {
			
			$scope.showInterval = window.setInterval( function() {
				
				if( $scope.selectedDocument ) {
					
					window.clearInterval( $scope.showInterval );
					let head = "Edit '" + $scope.selectedDocument.DocumentName.value + "' Document";
					return $scope.editDdmDocumentDialog.show(
							head,
							$scope.xs,
							$scope.selectedDocument,
							$scope.gv.isTask,
							!!( $scope.directivesScopes.ddmListScope &&
								$scope.directivesScopes.ddmListScope.selectedRow &&
								$scope.directivesScopes.ddmListScope.selectedRow.workID.value ),
							"edit" )
					.then( function( res ) {
						
						if( !res ){
							return
						}
						if( res.ok && res.data.changed ) {
							if( $scope.gv.isTask ){
								$scope.init();
							} else {
								return $scope.selectDDM( $scope.selectedDDMID )
							}
						};
					} )
					.caught( function( err ) {
						$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 10 );
					} )
					.finally( function() {
						$scope.selectedDocument = null;
						$timeout( () => $scope.$apply(), 10 );
					} );
				}
			}, 10 );
		},
		saveChangedDocuments : function() {
			
			let dataForSave = {
				rows:[]
			}
			var rows = $.extend( true, [], $scope.directivesScopes.ddmDocumentsScope.rows );
			for ( row of rows ){
				for ( key of Object.keys( row ) ){
					if( row[ key ] && row[ key ].edited ){
						dataForSave.rows.push( row );
						break;
					}
				}
			}
			for ( row of dataForSave.rows ){
				for ( key of Object.keys( row ) ){
					row[ key ] = row[ key ].value;
				}
				delete row.$$hashKey
			}
			
			$scope.modalScope.loading( "Please wait." );
			
			return $scope.ddmController.updateDDMDocumentsData( $scope.selectedDDMID, dataForSave )
			.then( function( res ){
				if( res.ok ) {
					if( !res.data ) {
						
						return $scope.modalScope.alert( "", "Data Successfully Saved.", "message" )
						.then( function() {
							
							$scope.directivesScopes.ddmListScope.dataChanged = false;
							$scope.directivesScopes.ddmDocumentsScope.dataChanged = false;
							return $scope.selectDDM( $scope.selectedDDMID )
						} )
					} else {
						return $scope.modalScope.alert( "", "Data Saved with error. " + res.data, "warning" )
						.then( function() {
							
							return $scope.selectDDM( $scope.selectedDDMID )
						} )
					}
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 10 );
			} )
			.finally( function() {
				
			} );
		},
		
		delDDM: function() {
			
			$scope.modalScope.confirm( "", "Are You Sure? Do You want to delete this DDM?", "quest" )
			.then( function( ok ) {
				if( ok ) {
					if( !$scope.directivesScopes.ddmListScope.selectedRow ) {
						return $scope.modalScope.alert( "", "DDM is not selected", "warning" )
					}
					return $scope.delDDMProcess( $scope.directivesScopes.ddmListScope.selectedRow.ID.value )
				};
			} )
		},
		
		gridDataChanged : function() {
			
			$scope.directivesScopes.ddmListScope.dataChanged = true;
			$scope.directivesScopes.ddmDocumentsScope.dataChanged = true;
		},
		
		calbackGridClick : function( row ) {
			
			$scope.clickedDDMID = ( row.DDMID ) ? row.DDMID.value :
				row.ID.value;
		},
		
		getDDMInfo : function() {
			
			if( !$scope.directivesScopes.ddmDocumentsScope.dataChanged
				|| ( $scope.directivesScopes.ddmDocumentsScope.dataChanged 
					&& ( !$scope.directivesScopes.ddmDocumentsScope.rows || $scope.directivesScopes.ddmDocumentsScope.rows.length == 0 ) )
				|| ( $scope.directivesScopes.ddmDocumentsScope.dataChanged 
					&& $scope.clickedDDMID == $scope.directivesScopes.ddmDocumentsScope.rows[ 0 ].DDMID.value )
			 ) {
				
				$scope.ddmInfoDialog.show( "DDM Info", $scope.directivesScopes.ddmListScope.selectedRow )
				.then( function( res ) {
					
				} )
				.caught( function( err ) {
					$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 10 );
				} )
				.finally( function() {
					$timeout( () => $scope.$apply(), 10 );
				} );
			}
		},
		
		selectDDM : function( ddmID ) {
			
			$scope.clickedDDMID = ddmID;
			if( ddmID ) {
				$timeout( () => {
					$scope.selectedDocument = null;
					$scope.selectedDDMID = ddmID;
					$scope.modalScope.loading( "Please wait." );
					$scope.getDDMDocuments( ddmID )
					.then( function( data ) {
						
						$scope.modalScope.close();
						$scope.ddmDocumentsData.data = data;
						
					} )
					.caught( function( err ) {
						$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 10 );
					} )
					.finally( function() {
						$timeout( () => $scope.$apply(), 10 );
					} );
				} );
			}
		},
		
		selectDDMDocument: function( data ) {
			
			$scope.selectedDocument = data;
			$timeout( () => $scope.$apply(), 10 );
		},
		
		deleteDocument: function() {
			
			$scope.modalScope.confirm( "", "Are You Sure? Do You want to delete this Document?", "quest" )
			.then( function( ok ) {
				if( ok ) {
					if( !$scope.selectedDocument ) {
						return $scope.modalScope.alert( "", "Document is not selected", "warning" )
					}
					return $scope.delDocumentProcess( $scope.selectedDocument.ID.value )
				};
			} )
		},
		
		delDocumentProcess: function( documentID ) {
			
			$scope.modalScope.loading( "Please wait." );
			return $scope.ddmController.deleteDDMDocument( documentID )
			.then( function( res ) {
				if( res.ok ) {
					return $scope.modalScope.alert( "", "Document Successfully deleted.", "message" )
					.then( function() {
						
						return $scope.selectDDM( $scope.selectedDDMID );
					} )
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 10 );
			} )
			.finally( function() {
				$timeout( () => $scope.$apply(), 10 );
			} );
		},
		
		delDDMProcess: function( ddmID ) {
			
			$scope.modalScope.loading( "Please wait." );
			return $scope.ddmController.deleteDDM( ddmID )
			.then( function( res ) {
				if( res.ok ) {
					return $scope.modalScope.alert( "", "DDM Successfully deleted.", "message" )
					.then( function() {
						
						return $scope.init();
					} )
				} else {
					
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 10 );
			} )
			.finally( function() {
				$timeout( () => $scope.$apply(), 10 );
			} );
		},
		
		addFiles: function(){
			
			return $scope.uploadDdmFileDialog.show( "Add files", null, "DDMUpload", $scope.xs )
			.then( function( res ) {
				if( !res ){
					return
				}
				if( res.ok ) {
					return $scope.init();
				};
			} )
			.caught( function( err ) {
				$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 10 );
			} )
			.finally( function() {
				$timeout( () => $scope.$apply(), 10 );
			} );
		},
		
		getSettings : function() {
			return $scope.ddmController.getSettings()
			.then( function( res ) {
				if( res.ok ) {
					return Promise.resolve( res.data );
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		
		getDDMList : function() {
			
			return $scope.ddmController.getDDMList()
			.then( function( res ) {
				if( res.ok ) {
					return Promise.resolve( res.data );
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		
		getDDMDocuments : function( ddmID ) {
			if( $scope.directivesScopes.ddmDocumentsScope ) {
				$scope.directivesScopes.ddmDocumentsScope.dataChanged = false;
			}
			return $scope.ddmController.getDDMDocuments( ddmID )
			.then( function( res ) {
				if( res.ok ) {
					$scope.countOfDocuments = res.data.length;
					return Promise.resolve( res.data );
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		
		startDDMWF : function() {
			if( !$scope.directivesScopes.ddmListScope.selectedRow ) {
				$timeout( () => $scope.modalScope.alert( "Message", "DDM is't selected.", "error" ), 10 );
				return;
			}
			$scope.wfController.startFillDDMProcessWF( $scope )
			.then( function( res ) {
				if( res.ok ) {
					$timeout( () => {
						$scope.modalScope.alert( "Message", "Processes successfully started.", "" )
						.then( function() {
							setTimeout( () => {
								$scope.init();
							}, 10 );
						} )
					}, 10 );
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		
		showTasksList : function() {
			
			if( !$scope.directivesScopes.ddmListScope.selectedRow ) {
				$timeout( () => $scope.modalScope.alert( "Message", "DDM is't selected.", "error" ), 10 );
				return;
			}
			$scope.wfController.getUserTasks( $scope );
		},
		
		taskDone : function( action, disposition ) {
			
			$scope.modalScope.loading( "Please wait." );
			$scope.wfController.taskDone(
				$scope.wfTaskData.fWFStatusData.WorkID,
				$scope.wfTaskData.fWFStatusData.SubWorkID,
				$scope.wfTaskData.fWFStatusData.TaskID,
				action,
				disposition )
			.then( function( res ) {
				
				if( res.ok ) {
					$scope.modalScope.alert( "Message", "Task successfully completed.", "" )
					.then( function() {
						setTimeout( () => {
							$scope.init();
						}, 10 );
					} )
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				
				$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 10 );
			} )
			.finally( function() {
				
				$timeout( () => $scope.$apply(), 10 );
			} );
		},
		
		checkOddRow : function( index, selected ) {
			if( !selected ){
				if( index%2 ){
					return true
				} else {
					return false
				}
			} else {
				return false;
			}
		},
		
		editTaskComment : function() {
			
			var workID = $scope.wfTaskData.fWFStatusData.WorkID,
				subWorkID = $scope.wfTaskData.fWFStatusData.SubWorkID,
				taskID = $scope.wfTaskData.fWFStatusData.TaskID;
			return $scope.editTaskCommentDialog.show( "Task comment: ( " + $scope.wfTaskData.fWFStatusData.taskTitle + ") ", $scope.wfTaskData.fWFStatusData.comment, $scope.wfTaskData.fWFStatusData.commentsHistory )
			.then( function( res ){
				if( res.ok ) {
					var comment = res.data;
					$scope.modalScope.loading( "Please wait." );
					return Promise.resolve( $.ajax( {
						type: "POST",
						url: gv.urlPrefix,
						data: {
							"func": "kpowfextention.saveTaskComment",
							"workID": workID,
							"subWorkID": subWorkID,
							"taskID": taskID,
							"comment": comment
						}
					} ) )
					.then( function( res ) {
						if( res.ok ) {
							$scope.wfTaskData.fWFStatusData.comment = comment;
							$scope.modalScope.alert( "Message", "Comment successfuly save.", "ok")
							.then( function() {
								$scope.init();
							} )
							
						} else {
							$scope.modalScope.close();
							throw new Error( res.errMsg )
						}
					} )
					.caught( function( err ) {
						setTimeout( () => {
							$scope.modalScope.alert( "Message", err.message, "error" );
						}, 200 );
					} )
					.finally( function() {
						setTimeout( () => {
							$scope.$apply();
						}, 200 );
					} );
				}
			} )
		},
		
		delUserForDiscipline: function( key, ukey ) {
			
			let ddmid = $scope.selectedDDMID;
			let disciplineID, urow, row = _.find( $scope.subDisciplines, { "$$hashKey": key } );
			if( !row ) {
				return;
			}
			
			disciplineID = row.id;
			urow = _.find( row.users, { "$$hashKey": ukey } );
			
			if( !urow ) {
				return;
			}
			
			let userID = urow.data.values[ 0 ];
			if( !userID ) {
				_.remove( row.users, { "$$hashKey": ukey } );
				setTimeout( () => {
					$scope.$apply();
				} );
				return
			}
			
			$scope.modalScope.loading( "Please wait." );
			
			return $scope.ddmController.delUserOfDiscipline( ddmid, disciplineID, userID )
			.then( function( res ) {
				
				if( res.ok ) {
					
					$scope.modalScope.alert( "", "Data Successfully Updated. ", "" )
					.then( function() {
						_.remove( row.users, { "$$hashKey": ukey } );
						setTimeout( () => {
							$scope.$apply();
						} );
						return
					} )
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 10 );
			} )
			.finally( function() {
				$scope.changeDisciplineUser();
				setTimeout( () => {
					
					$scope.$apply();
				}, 10 );
			} );
		},
		
		addUserForDiscipline: function( key ) {
			
			let row = _.find( $scope.subDisciplines, { "$$hashKey": key } );
			if( row ) {
				row.users.push( { data : {
					categoryKey	:	[1,2],
					ID	:	key + "_" + row.users.length + crypto.randomUUID(),
					values: [],
					displayValue:[]
				} } );
				setTimeout( () => {
					$scope.$apply();
				}, 200 );
			}
		},
		
		saveSubDisciplinesUsers : function() {
			
			var rows = $.extend( true, [], $scope.subDisciplines );
			for ( row of rows ) {
				for ( row2 of row.users ) {
					
					delete row2.$$hashKey;
					delete row2.categoryKey;
					delete row2.ID;
				}
				delete row.$$hashKey
			}
			if( !$scope.selectedDDMID ) {
				$scope.modalScope.alert( "", "DDMID is undefined.", "error" );
				return;
			}
			$scope.modalScope.loading( "Please wait." );
			
			return $scope.ddmController.saveDisciplinesData( $scope.selectedDDMID, rows )
			.then( function( res ) {
				
				if( res.ok ) {
					
					$scope.modalScope.alert( "", "Data Successfully Saved. ", "" );
					$scope.disciplineUsersSaved = true;
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 10 );
			} )
			.finally( function() {
				
			} );
		},
		
		init : function() {
			
			$( "#initialContainer" ).css( { "display" : "block" } );
			var selector = $( "#splitter-center" );
			jQ("#panel-left").resizable( {
				handles: "e",
				handleSelector: selector,
				resizeHeight: false,
				resizeWidth:true,
				aspectRatio: true,
				onDragEnd: function( e, $el, opt ) {
					
					$scope.leftPanelWidth = $el.width();
					jQ.cookie( "dc_leftPanelWidth", $scope.leftPanelWidth );
				}
			} );
			var lp = $("#panel-left"),
				initialWidth = jQ.cookie( "dc_leftPanelWidth" );
			if( initialWidth ) {
				
				lp.css( "width", initialWidth + "px" );
			} else {
				
				lp.css( "width", $scope.windowWidth / 2 + "px" );
			}
			$scope.$apply();
			$scope.leftPanelOldWidth = lp.width();
			
			if( !$scope.gv.isXMLUploader && $scope.gv.isTask ) {
				$scope.countOfDocuments = null;
				$scope.modalScope.loading( "Please wait." );
				return Promise.all( [
					$scope.getSettings(),
					$scope.ddmController.getDDMDocumentsForTask( $scope.gv.WorkID, $scope.gv.SubWorkID, $scope.gv.TaskID ),
					$scope.ddmController.getTaskDisciplinesData( $scope.gv.WorkID, $scope.gv.SubWorkID, $scope.gv.TaskID ),
					$scope.wfController.getDDMWFTaskData( $scope.gv.WorkID, $scope.gv.SubWorkID, $scope.gv.TaskID ),
					$scope.ddmController.getUGDisciplines( '', 0 )
				] )
				.spread( function( settings, data, disciplinesData, workData, disResposibleUsers ) {
					
					$scope.disciplineUsersSaved = true;
					$scope.disResposibleUsers = disResposibleUsers;
					if( !data.ok ) {
						throw new Error( data.errMsg );
					}
					
					if( !disciplinesData.ok ) {
						throw new Error( disciplinesData.errMsg );
					}
					
					if( $scope.subDisciplines.length == 0 ) {
						
						for( d of disciplinesData.data ) {
							
							if( d.isSub ) {
								
								for( key of Object.keys( data.data.disciplines ) ) {
									
									d[ 'users' ] = [];
									if( !data.data.disciplines[ d.id ] ) {
										continue;
									}
									for( ukey of Object.keys( data.data.disciplines[ d.id ] ) ) {
										if( data.data.disciplines[ d.id ][ ukey ].userID ) {
											$scope.disciplineUsersAssigned = true;
										}
										d[ 'users' ].push( { data : {
											categoryKey	:	[1,2],
											ID	:	key + "_" + crypto.randomUUID(),
											values: [ data.data.disciplines[ d.id ][ ukey ].userID ],
											displayValue: [ data.data.disciplines[ d.id ][ ukey ].userName ]
										} } );
									}
								}
								if( !d[ 'users' ] ) {
									
									d[ 'users' ] = [];
								}
								$scope.subDisciplines.push( d );
							}
						}
					}
					$scope.xs = settings;
					$scope.countOfDocuments = data.data.documents.length;
					$scope.disciplineValues = ( $scope.xs.disciplineLetters ) ? $scope.xs.disciplineLetters : [];
					$scope.lightingsRules = ( $scope.xs.lightingsRules ) ? $scope.xs.lightingsRules : [];
					
					if( workData.ok ) {
						$scope.wfTaskData = workData.data;
					};
					$scope.ddmTaskDocumentsData = {
						"columns": [ {
							name : "icon",
							id : "icon",
							renderType : "icon",
							noResize : true,
							show : true,
							showHeaderText :false,
							showHeaderIcon : false,
							initialWidth : 40
						}, {
							name : "#",
							id : "RowNumber",
							show : true,
							showHeaderText : true,
							showHeaderIcon : false,
							initialWidth : 60
						} ],
						"data":[] 
					};
					
					if( data.ok ) {
						$scope.selectedDDMID = data.data.documents[ 0 ].DDMID.value;
					}
					
					$scope.modalScope.close();
					$scope.xs.lightingsRules = $scope.xs.lightingsRules.sort( ( a, b ) => a.order - b.order );
					
					if( data.ok ) {
						
						$scope.ddmTaskDocumentsData.data = data.data.documents;
						for( d of $scope.ddmTaskDocumentsData.data ) {
							
							if( d.LeadsData.value ) {
								
								let rule, tData = JSON.parse( d.LeadsData.value );
								let item = tData.def;
								
								for ( rule of $scope.xs.lightingsRules ) {
									
									let ruleRes = eval( rule.rule );
									if( ruleRes ) {
										
										d[ "background" ] = ruleRes;
										break;
									}
								}
								
								for( key of Object.keys( tData.data ) ) {
									
									for( i of $scope.disciplineValues ) {
										
										if( i.id == tData.data[ key ].value ) {
											
											d[ key ] = { edited : false,
												type : "text",
												value : i.value
											}
										}
									}
								}
							}
						}
					} else {
						
						throw new Error( data.errMsg );
					}
					
					for ( c of $scope.xs.compliances ) {
							
						var iconSrc = "#";
						switch( c.name ) {
							case "Number":
								iconSrc = gv.imgPrefix + "kpodocextension/digitalcatalog/img/number.png";
							break;
							default:
								iconSrc = gv.imgPrefix + "kpodocextension/digitalcatalog/img/list2.png"
							break;
						}
						$scope.ddmTaskDocumentsData.columns.push( {
							name : c.name,
							id:c.column,
							show:true,
							showHeaderText:true,
							showHeaderIcon: true,
							editable:c.isEditable,
							initialWidth:( c.initialWidth ) ? c.initialWidth : null,
							icon: iconSrc
						} );
					};
					
					if( disciplinesData.data ) {
						
						for ( c of disciplinesData.data ) {
								
							var iconSrc = gv.imgPrefix + "kpodocextension/digitalcatalog/img/list2.png";
							
							$scope.ddmTaskDocumentsData.columns.push( {
								name : c.name,
								id:c.id,
								show:true,
								showHeaderText:true,
								showHeaderIcon: true,
								editable:c.isEditable,
								initialWidth:200,
								icon: iconSrc
							} );
						};
					}
				} )
				.caught( function( err ) {
					
					$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 10 );
				} )
				.finally( function() {
					
					$timeout( () => $scope.$apply(), 10 );
				} );
			}
			
			if( $scope.gv.isXMLUploader && !$scope.gv.isTask ) {
				
				$scope.selectedDDMID = null;
				$scope.countOfDocuments = null;
				$scope.modalScope.loading( "Please wait." );
				
				if( $scope.directivesScopes.ddmListScope && $scope.directivesScopes.ddmListScope.selectedRow ) {
					$scope.directivesScopes.ddmListScope.selectedRow = null;
				}
				
				return Promise.all( [
					$scope.getSettings(),
					$scope.getDDMList()
				] )
				.spread( function( settings, ddmListData ) {
					$scope.xs = settings;
					$scope.disciplineValues = ( $scope.xs.disciplineLetters ) ? $scope.xs.disciplineLetters : [];
					$scope.lightingsRules = ( $scope.xs.lightingsRules ) ? $scope.xs.lightingsRules : [];
					$timeout( () => {
						
						$scope.ddmDocumentsData = {
							"columns": [ {
								name : "icon",
								id : "icon",
								renderType : "icon",
								noResize : true,
								show : true,
								showHeaderText :false,
								showHeaderIcon : false,
								initialWidth : 40
							}, {
								name : "#",
								id : "RowNumber",
								show : true,
								showHeaderText : true,
								showHeaderIcon : false,
								initialWidth : 60
							} ],
							"data":[] 
						};
						
						for ( c of $scope.xs.compliances ) {
							var iconSrc = "#";
							switch( c.name ) {
								case "Number":
									iconSrc = gv.imgPrefix + "kpodocextension/digitalcatalog/img/number.png";
								break;
								default:
									iconSrc = gv.imgPrefix + "kpodocextension/digitalcatalog/img/list2.png"
								break;
							}
							$scope.ddmDocumentsData.columns.push( {
								name : c.name,
								id:c.column,
								show:true,
								showHeaderText:true,
								showHeaderIcon: true,
								editable:c.isEditable,
								initialWidth:( c.initialWidth ) ? c.initialWidth : null,
								icon: iconSrc
							} );
						};
						
						$scope.ddmListData = {
							"columns": [ {
								name:"icon",
								id:"icon",
								renderType:"icon",
								show:true,
								noResize : true,
								showHeaderText:false,
								showHeaderIcon: false,
								initialWidth : 40
							}, {
								name:"Project Name",
								id:"fullname",
								show:true,
								noResize : true,
								//display:"contents",
								renderType : "text",
								showHeaderText:true,
								showHeaderIcon: true,
								icon:gv.imgPrefix + "kpodocextension/digitalcatalog/img/list2.png",
								initialWidth : 400
							} ],
							"data":[]
						};
						$scope.ddmListData.data = ddmListData;
						
						$scope.modalScope.close();
					}, 200 )
				} )
				.caught( function( err ) {
					$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 10 );
				} )
				.finally( function() {
					if( $scope.directivesScopes.ddmDocumentsScope ) {
						
						$scope.directivesScopes.ddmDocumentsScope.dataChanged = false;
					}
					$timeout( () => $scope.$apply(), 10 );
				} );
			}
		}
	};
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$scope.init();
		}
	}, 10 );
	
	var w = angular.element($window);
	
	$scope.getWindowDimensions = function () {
		return {
			'h': w.height(),
			'w': w.width()
		};
	};
	
	$scope.$watch( $scope.getWindowDimensions, function (newValue, oldValue) {
		
		$scope.windowHeight = newValue.h;
		$scope.windowWidth = newValue.w;
	}, true );
	
} );