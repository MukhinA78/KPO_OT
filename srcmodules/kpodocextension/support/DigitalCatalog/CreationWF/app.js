app.controller( 'mainCtrl', function( $scope, $timeout, $controller, Model, $window ) {
	var scopeBody = {
		nodeID : gv.nodeID,
		gv : gv,
		cs : gv.cs,
		ms : gv.ms,
		isAdmin : gv.isAdmin,
		isDCAdmin: gv.isDCAdmin,
		wf : {
			WorkID : null
		},
		urlPrefix: gv.urlPrefix,
		imgPrefix: gv.imgPrefix,
		stepPrefix: "CtepCat_",
		mainPrefix: "MainCat_",
		mainAttrs : { attrs:[], attrsExt:[] },
		stepAttrs : { attrs:[], attrsExt:[] },
		WFStatusButtons:[],
		previewSteps: [],
		allCascadeDictionariesAttributes:[],
		filesList:[],
		model : new Model(),
		prevEnabled : false,
		nextEnabled : false,
		dirty : false,
		leftPanelWidth : 800,
		leftPanelOldWidth: 0,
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
			if( lp.width() <  $scope.windowWidth - 30 &&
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
		generateDocsListZIP : function() {
			return $scope.modalScope.confirm("", "Are You sure? Do You want to generate ZIP of documents right now?", "quest" )
			.then( function( res ) {
				if( res ) {
					$scope.modalScope.loading( "Please wait." );
					return $scope.model.generateDocsZIP( $scope.nodeID )
					.then( function( res ) {
						$scope.modalScope.alert( "Message", "ZIP file successfully generated.", "" );
					} )
					.caught( function( err ) {
						$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 200 );
					} )
				}
			} )
		},
		generateDocsXLSXList : function() {
			return $scope.modalScope.confirm("", "Are You sure? Do You want to generate document list right now?", "quest" )
			.then( function( res ) {
				if( res ) {
					$scope.modalScope.loading( "Please wait." );
					return $scope.model.generateDocsXLSXList( $scope.nodeID )
					.then( function( res ) {
						$scope.modalScope.alert( "Message", "Document list successfully generated.", "" );
					} )
					.caught( function( err ) {
						$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 200 );
					} )
				}
			} )
		},
		createImmediately : function() {
			return $scope.modalScope.confirm("", "Are You sure? Do You want to create project right now?", "quest" )
			.then( function( res ) {
				if( res ) {
					$scope.modalScope.loading( "Please wait." );
					return $scope.model.CreatePrImmediately( $scope.nodeID )
					.then( function( res ) {
						$scope.modalScope.alert( "Message", "Project successfully added to queue.", "" );
					} )
					.caught( function( err ) {
						$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 200 );
					} )
				}
			} )
		},
		returnStepBack : function() {
			return $scope.modalScope.confirm("", "Are You sure? Do You want to move WF back?", "quest" )
			.then( function( res ) {
				if( res ) {
					var workID = $scope.wf.WorkID,
						subWorkID = $scope.wf.SubWorkID,
						taskID = $scope.wf.TaskID
						isDCAdmin = $scope.isDCAdmin;
					$scope.modalScope.loading( "Please wait." );
					return $scope.model.taskDoneAdmin( workID, subWorkID, taskID, "Custom", "Return", isDCAdmin )
					
					.then( function( res ) {
						$scope.mainTaskID = null;
						$scope.init();
					} )
					.caught( function( err ) {
						$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 200 );
					} )
					.finally( function() {
						$timeout( () => $scope.$apply(), 200 );
					} );
				}
			} )
		},
		
		saveAttrs : function() {
			
			$scope.modalScope.loading( "Please wait." );
			let i, a, c, dataForSave = [], allAttrs = $.extend( true, {}, $scope.allAttrs );
			for( a of Object.keys( allAttrs ) ) {
				for( i = allAttrs[a].Children.length - 1; i >=0; i-- ) {
					if( allAttrs[a].Children[ i ].isExtension == 1 ) {
						allAttrs[a].Children.splice( i, 1 );
					}
				}
				dataForSave.push( allAttrs[a].Children )
			}
			for( c of dataForSave ) {
				for( a of c ) {
					delete a[ 'instance' ];
				}
			}
			
			return Promise.map( dataForSave,  function( attrs ) {
				return $scope.model.saveAttrs( attrs, $scope.nodeID )
			} )
			.then( function( res ) {
				let mainAttrsSaveObj = $.extend( true, [], $scope.mainAttrs.attrs );
				let stepAttrsSaveObj = $.extend( true, [], $scope.stepAttrs.attrs );
				let mainAttrsExt = [];
				let stepAttrsExt = [];
				_.forEach( mainAttrsSaveObj, function( attr ) {
					if( attr.isExtension == 1 ) {
						mainAttrsExt.push( attr );
					}
				} );
				_.forEach( stepAttrsSaveObj, function( attr ) {
					if( attr.isExtension == 1 ) {
						stepAttrsExt.push( attr );
					}
				} );
				return Promise.map( [ mainAttrsExt, stepAttrsExt ],  function( _attrs ) {
					
					return $scope.model.saveExtAttrs( $scope.nodeID, _attrs )
					.then( function( res ) {
						return Promise.resolve( true );
					} )
					
				} )
				.then( function( res ) {
					$scope.dirty = false;
					$scope.modalScope.alert( "Message", "Data successfully saved.", "" );
					return Promise.resolve( true );
				} )
			} )
			.caught( function( err ) {
				$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 200 );
			} )
			.finally( function() {
				$timeout( () => $scope.$apply(), 200 );
			} );
		},
		initiateMDRWF : function() {
			return $scope.modalScope.confirm("", "Initiate MDR creation WF for this document?", "quest" )
			.then( function( res ) {
				if( res ) {
					$scope.modalScope.loading( "Please wait." );
					return $scope.model.InitiateWF( $scope.cs.MDRCreationWFMapID, $scope.nodeID )
					.then( function( res ) {
						$scope.modalScope.alert( "Message", "WF successfully started.", "ok" )
						.then( function() {
							$scope.init();
						} )
					} );
				}
			} )
			.caught( function( err ) {
				$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 200 );
			} )
			.finally( function() {
				$timeout( () => $scope.$apply(), 200 );
			} );
		},
		taskDone : function( xAction, Disposition ){
			var workID = $scope.wf.WorkID,
				subWorkID = $scope.wf.SubWorkID,
				taskID = $scope.wf.TaskID;
			$scope.modalScope.loading( "Please wait." );
			return $scope.model.taskDone( workID, subWorkID, taskID, xAction, Disposition )
			
			.then( function( res ) {
				$scope.mainTaskID = null;
				$scope.init();
			} )
			.caught( function( err ) {
				$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 200 );
			} )
			.finally( function() {
				$timeout( () => $scope.$apply(), 200 );
			} );
		},
		setEnabledPrevNext : function( taskID ) {
			//$scope.mainWorkID;
			$scope.prevEnabled = false;
			$scope.nextEnabled = false;
			$scope.previewSteps = [];
			var foundInGr = false;
			var i, j, s, s1, mainI = 0;
			for( i = 0; i < $scope.ms.stepsOrder.length; i++ ) {
				s = $scope.ms.stepsOrder[ i ];
				if( s.stepID == $scope.mainTaskID ) {
					mainI = i;
					break
				} else {
					if( !foundInGr ) {
						$scope.previewSteps.push( s );
					}
				}
				
				if( s.type == 1 ) {
					
					for( j = 0; j < s.gr.length; j++ ) {
						s1 = s.gr[ j ];
						if( s1.stepID != $scope.mainTaskID ) {
							$scope.previewSteps.push( s1 );
						}
					}
					var found = false;
					for( j = 0; j < s.gr.length; j++ ) {
						s1 = s.gr[ j ];
						if( s1.stepID == $scope.mainTaskID ) {
							found = true;
							foundInGr = true;
							mainI = i;
							$scope.previewSteps.push( { "stepID" : $scope.mainTaskID, "type" : 0 } );
							break
						}
					}
					if( found ){
						break
					}
				}
			};
			for( i = 0; i < $scope.ms.stepsOrder.length; i++ ) {
				s = $scope.ms.stepsOrder[ i ];
				if( s.stepID == taskID ) {
					break
				}
				
				if( s.type == 1 ) {
					var found = false;
					for( j = 0; j < s.gr.length; j++ ) {
						s1 = s.gr[ j ];
						if( s1.stepID == taskID ) {
							found = true;
							break;
						}
					}
					if( found ){
						break;
					}
				}
			}
			if( i > 0 ) {
				$scope.prevEnabled = true;
			}
			if( i < $scope.ms.stepsOrder.length - 1 && i < mainI ) {
				$scope.nextEnabled = true;
			} else if( mainI == i && i < $scope.previewSteps.length && $scope.previewSteps.length > 1 && $scope.previewSteps[i].type == 1 ){
				
				for( j = i + 1; j < $scope.previewSteps.length; j++ ) {
					s = $scope.previewSteps[ j ]
					if( s.stepID == taskID && j < $scope.previewSteps.length - 1 ) {
						$scope.nextEnabled = true;
					}
				}
			}
			$scope.previewSteps.push( { 'stepID' : $scope.mainTaskID, 'type' : 0 } );
		},
		showPrevAttrs2: function() {
			var i;
			if( $scope.previewSteps.length == 1 ) {
				$scope.init( $scope.previewSteps[ 0 ].stepID );
			} else {
				var found = false;
				for( i = 0; i<$scope.previewSteps.length; i++ ) {
					var s = $scope.previewSteps[ i ];
					if( s.stepID == $scope.currentTaskID ) {
						if( i == 0 ){
							$scope.init( $scope.previewSteps[ i ].stepID );
						} else
						if( $scope.previewSteps[ i - 1 ].type == 0 ){
							$scope.init( $scope.previewSteps[ i - 1 ].stepID );
						} else {
							$scope.init( $scope.previewSteps[ i - 2 ].stepID );
						}
						found = true; 
						break;
					}
					
				}
			}
		},
		showPrevAttrs: function() {
			if( $scope.dirty ) {
				return $scope.modalScope.confirm("", "Data has been changed. If continue then changed data will be lost. Continue?", "warning" )
				.then( function( res ) {
					if( res ) {
						$scope.showPrevAttrs2();
						$scope.dirty = false;
					}
				} )
			} else {
				$scope.showPrevAttrs2();
			}
		},
		showNextAttrs2: function() {
			var i;
			if( $scope.previewSteps.length == 1 ) {
				$scope.init( $scope.mainTaskID );
			} else {
				for( i = 0; i<$scope.previewSteps.length; i++ ) {
					var s = $scope.previewSteps[ i ];
					if( s.stepID == $scope.currentTaskID ){
						$scope.init( $scope.previewSteps[ i + 1 ].stepID );
						break;
					}
				}
			}
		},
		showNextAttrs: function() {
			if( $scope.dirty ) {
				return $scope.modalScope.confirm("", "Data has been changed. If continue then changed data will be lost. Continue?", "warning" )
				.then( function( res ) {
					if( res ) {
						$scope.showNextAttrs2();
						$scope.dirty = false;
					}
				} )
			} else {
				$scope.showNextAttrs2();
			}
		},
		editTaskComment : function( readonly ) {
			var workID =$scope.wf.WorkID,
				subWorkID = $scope.wf.SubWorkID,
				taskID = $scope.wf.TaskID;
			return $scope.editTaskCommentDialog.show( "Task comment: ( " + $scope.wf.Task_Title + ") ", $scope.wf.comment, $scope.wf.commentsHistory, readonly )
			.then( function( res ){
				if( res.ok ) {
					var comment = res.data;
					$scope.modalScope.loading( "Please wait." );
					return $scope.model.saveTaskComment( workID, subWorkID, taskID, comment )
					.then( function( res ) {
						
						$scope.wf.comment = comment;
						$scope.modalScope.alert( "Message", "Comment successfuly save.", "ok")
						.then( function() {
							$scope.init();
						} )
					} )
					.caught( function( err ) {
						$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 200 );
					} )
					.finally( function() {
						$timeout( () => $scope.$apply(), 200 );
					} );
				}
			} )
		},
		changeAttrValue : function( attr ) {
			
			if( $scope.allAttrs ) {
				$scope.model.setRealTimeHideDisable( attr.categoryKey[0], attr.ID, $scope.allAttrs, $scope.depSettings, attr.values[0], $scope );
			}
		},
		init : function( taskID ) {
			
			$scope.modalScope.loading( "Please wait." );
			return Promise.all( [
				$scope.model.getInitWFData( $scope, taskID ),
				$scope.model.getFiles( $scope.nodeID ),
				$scope.model.getCompletionStatuses( $scope.nodeID ),
				$scope.model.getDependenciesSettings() ] )
			.spread( function( data, files, c_statuses, depSettings ) {
				
				$scope.depSettings = $scope.model.makeDependencyObject( depSettings );
				
				$scope.filesList = files;
				$scope.c_statuses = c_statuses;
				if( data && data.fWFStatusData && data.fWFStatusData.WorkID ) {
					
					//if( !taskID )
					$scope.mainTaskID = ( $scope.mainTaskID ) ? $scope.mainTaskID : data.fWFStatusData.TaskID;
					$scope.currentTaskID = ( taskID ) ? taskID : $scope.mainTaskID;
					
					$scope.wf = data.fWFStatusData;
					$scope.wfCurrent = data.currentWFStatusData;
					$scope.wf.WfName = "Workflow: " + $scope.wf.WfName;
					
					$scope.WFStatusButtons = data.fWFStatusButtons;
					$scope.setEnabledPrevNext( ( taskID ) ? taskID : $scope.mainTaskID );
					
					$scope.stepCatKey =  "{" + ( ( data.attrsObj.stepCat ) ? data.attrsObj.stepCat : "" ).toString() + "}";
					$scope.generalCatKey =  "{" + ( ( data.attrsObj.generalCat ) ? data.attrsObj.generalCat : "" ).toString() + "}"
					$scope.allAttrs = data.attrsObj.categories;
					
					// set default hide/disable
					$scope.allAttrs = $scope.model.setDefaultHideDisable( $scope.allAttrs, $scope.depSettings );
					$scope.mainAttrs.attrs = $scope.allAttrs[ $scope.generalCatKey ].Children;
					if( data.attrsObj.generalCat ) {
						$scope.mainAttrs.attrsExt = data.attrsObj.extCatObj[ data.attrsObj.generalCat[0].toString() ];
					}
					if( data.attrsObj.stepCat ) {
						$scope.stepAttrs.attrsExt = data.attrsObj.extCatObj[ data.attrsObj.stepCat[0].toString() ];
					}
					_.forEach( $scope.mainAttrs.attrsExt, function( attr ) {
						if ( ( typeof attr.Definition === 'string' || attr.Definition instanceof String ) && attr.Definition != '' ) {
							attr.Definition = JSON.parse( attr.Definition );
						}
						if ( ( typeof attr.values === 'string' || attr.values instanceof String ) && attr.values != '' ) {
							attr.values = JSON.parse( attr.values );
						}
					} );
					
					_.forEach( $scope.stepAttrs.attrsExt, function( attr ) {
						if ( ( typeof attr.Definition === 'string' || attr.Definition instanceof String ) && attr.Definition != '' ) {
							attr.Definition = JSON.parse( attr.Definition );
						}
						if ( ( typeof attr.values === 'string' || attr.values instanceof String ) && attr.values != '' ) {
							attr.values = JSON.parse( attr.values );
						}
					} );
					
					let a, a1, k, c, catKeys = Object.keys( $scope.allAttrs );
					for( k of catKeys ){
						
						c = $scope.allAttrs[ k ].Children;
						for( a of c ){
							
							if( a.Type == 601 || a.Type == 621 ) {
								a.instance = null;
								let found = false;
								for( a1 of $scope.allCascadeDictionariesAttributes ) {
									if( a.categoryKey[0] == a1.categoryKey[0] 
										&& a.categoryKey[1] == a1.categoryKey[1] && a.ID == a1.ID ){
										found = true;
										break;
									}
								}
								if( !found ) {
									$scope.allCascadeDictionariesAttributes.push( a );
								}
							}
						}
					}
					
					if( !data.attrsObj.found ) {
						$scope.stepAttrs.attrs = null;
						if( $scope.wf.Task_Title.toLowerCase()!= 'finish') {
							return $scope.modalScope.alert( "Message", "Correspondence of category to step is not found.", "warning")
							.then( function(){
								
								return true;
							} );
						}
					} else {
						if( $scope.allAttrs[ $scope.stepCatKey ] ) {
							$scope.stepAttrs.attrs = $scope.allAttrs[ $scope.stepCatKey ].Children;
							if( $scope.stepAttrs.attrs.length == 0 ) {
								// For show category name if category not exist attributes
								$scope.stepAttrs.attrs = [ {
									"categoryDisplayName" : $scope.allAttrs[ $scope.stepCatKey ].DisplayName
								} ];
							}
						} else {
							$scope.stepAttrs.attrs = [];
						}
					}
				}
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$timeout( () => $scope.modalScope.alert( "Message", err.message, "error" ), 200 );
			} )
			.finally( function() {
				$timeout( () => {
					$("#initialContainer").css( {"display":"block"} );
					$scope.$apply();
					var selector = $("#splitter-center");
					jQ("#panel-left").resizable( {
						handles: "e",
						handleSelector: selector,
						//touchActionNone:true,
						resizeHeight: false,
						resizeWidth:true,
						aspectRatio: true,
						onDragEnd: function( e, $el, opt ) {
							
							$scope.leftPanelWidth = $el.width();
							jQ.cookie( "dc_leftPanelWidth", $scope.leftPanelWidth );
						}
					} );
					//$("#panel-left").resizable( { handleSelector: ".splitter-v" } );
					var lp = $("#panel-left"),
						initialWidth = jQ.cookie( "dc_leftPanelWidth" );
					if( initialWidth ) {
						lp.css( "width", initialWidth + "px" );
					} else {
						lp.css( "width", $scope.windowWidth / 2 + "px" );
					}
					$scope.leftPanelOldWidth = lp.width();
				}, 100 );
			} );
		}
	};
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			$scope.$on( 'changeAttributeValue', function( event, data ) {
				$scope.changeAttrValue( data );
			} )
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