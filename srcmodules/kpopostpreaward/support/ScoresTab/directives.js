angular.module( "ScoreDirectives", ["ng"] )
.directive('maincontent', function ($window) {
	return function (scope, element) {
		var w = angular.element($window);
		scope.min_mainw = 480;
		scope.getWindowDimensions = function () {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch(scope.getWindowDimensions, function (newValue, oldValue) {
			
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.mainw = newValue.w/3 - 20;
			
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
					'width': '100%',
					'height': ( newValue.h - 360 )
				};
			};
			scope.stylefull = function () {
				
				return {
					'width': scope.windowWidth - 40,
					'min-width': scope.min_mainw
				};
			};
			scope.stylewh = function ( w, h ) {
				
				return {
					'width': (w)?scope.mainw - w : scope.mainw,
					'min-width': (w)?scope.min_mainw - w : scope.min_mainw,
					'height': h
				};
			};
			scope.stylew = function ( w ) {
				return {
					'width': (w)?scope.mainw - w : scope.mainw,
					'min-width': (w)?scope.min_mainw - w : scope.min_mainw
				};
			};
			scope.stylewhabs = function ( w, h ) {
				return {
					'width': (w)?scope.mainw - w : scope.mainw,
					'min-width': (w)?scope.min_mainw - w : scope.min_mainw,
					'height': '100%'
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
.directive( "workflowStatus", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel: '=?',
			appScope:'=?',
			parentNodeId: '@',
			messageScope:"=",
			headerSrc:"@",
			imgPrefix:"@",
			negative:"=?"
		},
		require: 'ngModel',
		templateUrl: "../img/kpopostpreaward/ScoresTab/templates/workflowStatus.html",
		link: function ( scope, element, attrs, controller ) {
			
			//Initiate model data
			scope.type = "score";
			scope.isWFAdmin = scope.appScope.isWFAdmin;
			scope.title = ( scope.ngModel && scope.ngModel.title ) ? scope.ngModel.title : "";
			scope.contentIsDisabled = ( scope.ngModel && scope.ngModel.disabled ) ? scope.ngModel.disabled : false;
			scope.takeAssignment = function() {
				
				scope.messageScope.confirm( "", "Are You Sure? Task will be assigned to You.", "quest" )
				.then( function( res ) {
					if( !res ){
						return
					}
					scope.messageScope.loading( "Please wait." );
					return Promise.resolve( $.ajax( {
						type: "POST",
						url: gv.urlPrefix,
						data: {
							"func": "kpowfextention.StepReassign",
							"WorkID": scope.appScope.WFStatusData.WorkID,
							"SubWorkID": scope.appScope.WFStatusData.SubWorkID,
							"TaskID": scope.appScope.WFStatusData.TaskID
						}
					} ) )
					.then( function( res ) {
						
						if( res.ok ) {
							
							scope.appScope.init();
							scope.messageScope.close();
						} else {
							throw new Error( res.errMsg )
						}
						return res;
					} )
					.caught( function( err ) {
						
						setTimeout( function() {
							scope.messageScope.alert( "Message", err.message, "error");
						}, 200 );
					} )
					.finally( function() {
						setTimeout( function(){
							scope.$apply();
						}, 200 );
					} )
				} )
			};
			
			angular.element( document ).ready( function() {
				
			});
		}
	};
} ] )
.directive( "score", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel: '=?',
			scoreId: '=',
			readOnly: '=',
			parentNodeId: '@',
			uploadedFileName: '=',
			messageScope:"=",
			headerSrc:"@",
			imgPrefix:"@",
			dataChanged: '=?'
		},
		require: 'ngModel',
		templateUrl: "../img/kpopostpreaward/ScoresTab/templates/score.html",
		link: function ( scope, element, attrs, controller ) {
			//Initiate model data
			scope.dataChanged = false;
			scope.type = "score";
			scope.title = scope.ngModel.title;
			scope.contentIsDisabled = scope.ngModel.disabled;
			scope.clickScore = function( scoreId, idNum ) {
				var scoresRow = $( "[name='scores-row-" + scoreId + "']" ),
					currentState = $( "#scores-checkbox-" + scope.scoreId + "-" + idNum ).is(':checked');
					
				_.forEach( scoresRow, function( chbox ) {
					if( chbox.id != "scores-checkbox-" + scope.scoreId + "-" + idNum && currentState ) {
						$( chbox ).prop( "checked", !currentState );
					}
				} );
				if( currentState ) {
					scope.ngModel.score = idNum;
				} else {
					scope.ngModel.score = null;
				}
				scope.dataChanged = true;
				scope.$parent.markChangeData( scope.dataChanged );
			};
			scope.changeComment = function(){
				scope.dataChanged = true;
				scope.$parent.markChangeData( scope.dataChanged );
			};
			scope.changeAction = function(){
				scope.dataChanged = true;
				scope.$parent.markChangeData( scope.dataChanged );
			};
			scope.showCommentsHisory = function() {
				return scope.$parent.getHistoryDataDialog.show( "Comments history for: ", 
						scope.scoreId,
						scope.parentNodeId,
						scope.uploadedFileName, "comments")
					.then( function( res ){
						
						return null;
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.showActionsHisory = function() {
				return scope.$parent.getHistoryDataDialog.show( "Actions history for: ", 
						scope.scoreId,
						scope.parentNodeId,
						scope.uploadedFileName, "actions")
					.then( function( res ){
						
						return null;
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.editComment = function() {
				return scope.$parent.editTextDialog.show( "Edit comment for: ", scope.parentNodeId, scope.uploadedFileName, scope.scoreId, scope.ngModel.comments )
					.then( function( res ){
					if( res.ok && res.data ) {
						
						if( scope.ngModel.comments != res.data ) {
							scope.changeComment();
						}
						scope.ngModel.comments = res.data;
					} else {
						if( !res.ok ) {
							throw new Error( res.errMsg );
						} else {
							return null;
						}
					}
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.editActions = function() {
				return scope.$parent.editTextDialog.show( "Edit actions for: ", scope.parentNodeId, scope.uploadedFileName, scope.scoreId, scope.ngModel.actions )
					.then( function( res ){
					if( res.ok && res.data ) {
						if( scope.ngModel.actions != res.data ) {
							scope.changeAction();
						}
						scope.ngModel.actions = res.data;
					} else {
						if( !res.ok ) {
							throw new Error( res.errMsg );
						} else {
							return null;
						}
					}
				} )
				.caught( function( err ) {
					setTimeout( function() {
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.showFiles = function() {
				return scope.$parent.getFilesDialog.show( "List", scope.parentNodeId, scope.scoreId, scope.uploadedFileName, scope.readOnly )
				.then( function( res ) {
					if( res.ok && res.data.length == 0 ) {
						scope.changeAction();
					} else {
						if( !res.ok ) {
							throw new Error( res.errMsg );
						} else {
							return null;
						}
					}
				} )
				.caught( function( err ) {
					setTimeout( function() {
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function() {
						scope.$apply();
					}, 200 );
				} )
			};
			scope.addFiles = function() {
				return scope.$parent.uploadFilesDialog.show( "Add files", scope.parentNodeId, scope.uploadedFileName, scope.scoreId )
				.then( function( res ) {
					if( res.ok && res.data && res.data.nodeID ) {
						scope.changeAction();
						scope.ngModel.file.fileID = res.data.nodeID;
					} else {
						if( !res.ok ) {
							throw new Error( res.errMsg );
						} else {
							return null;
						}
					}
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.addFile = function() {
				return scope.$parent.uploadFileDialog.show( "Add file", scope.parentNodeId, scope.uploadedFileName, scope.scoreId )
					.then( function( res ){
					if( res.ok && res.data && res.data.nodeID ) {
						scope.ngModel.file.fileID = res.data.nodeID;
						scope.ngModel.file.fileName = res.data.nodeName;
					} else {
						if( !res.ok ) {
							throw new Error( res.errMsg );
						} else {
							return null;
						}
					}
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.deleteFile = function() {
				scope.messageScope.loading( "Please wait." );
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func": "ppawards.deleteFile",
						"parentID": scope.parentNodeId,
						"nodeID": scope.ngModel.file.fileID,
						"scoreId": scope.scoreId
					}
				} ) )
				.then( function( res ) {
					if( res.ok ) {
						scope.messageScope.close();
						scope.ngModel.file.fileID = null;
						scope.ngModel.file.fileName = "";
					} else {
						scope.ngModel.file.fileID = null;
						scope.ngModel.file.fileName = "";
						scope.messageScope.close();
						throw new Error( res.errMsg )
					}
					scope.messageScope.close();
					return res;
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			angular.element( document ).ready( function() {
				scope.actions = scope.ngModel.actions;
				scope.comments = scope.ngModel.comments;
				var scoresRow = $( "[name='scores-row-" + scope.scoreId + "']" );
				_.forEach( scoresRow, function( chbox ) {
					if( chbox.id == "scores-checkbox-" + scope.scoreId  + "-" + scope.ngModel.score ) {
						$( chbox ).prop( "checked", true );
					}
				} )
				scope.$apply();
			});
		}
	};
} ] )
.directive( "scoreBool", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel: '=?',
			scoreId: '=',
			readOnly: '=',
			parentNodeId: '@',
			uploadedFileName: '=',
			messageScope:"=",
			headerSrc:"@",
			imgPrefix:"@",
			dataChanged: '=?'
		},
		require: 'ngModel',
		templateUrl: "../img/kpopostpreaward/ScoresTab/templates/scoreBoolean.html",
		link: function ( scope, element, attrs, controller ) {
			//Initiate model data
			scope.dataChanged = false;
			scope.type = "booleanScore";
			scope.title = scope.ngModel.title;
			scope.contentIsDisabled = scope.ngModel.disabled;
			scope.isUploaded = false;
			scope.clickScore = function( scoreId, idNum ) {
				var scoresRow = $( "[name='scores-row-" + scoreId + "']" ),
					currentState = $( "#scores-checkbox-" + scope.scoreId + "-" + idNum ).is(':checked');
					
				_.forEach( scoresRow, function( chbox ) {
					if( chbox.id != "scores-checkbox-" + scope.scoreId + "-" + idNum && currentState ) {
						$( chbox ).prop( "checked", !currentState );
					}
				} );
				if( currentState ) {
					scope.ngModel.score = idNum;
				} else {
					scope.ngModel.score = null;
				}
				scope.dataChanged = true;
				scope.$parent.markChangeData( scope.dataChanged );
			};
			scope.changeComment = function(){
				scope.dataChanged = true;
				scope.$parent.markChangeData( scope.dataChanged );
			};
			scope.changeAction = function(){
				scope.dataChanged = true;
				scope.$parent.markChangeData( scope.dataChanged );
			};
			scope.showCommentsHisory = function() {
				return scope.$parent.getHistoryDataDialog.show( "Comments history for: ", 
						scope.scoreId,
						scope.parentNodeId,
						scope.uploadedFileName, "comments")
					.then( function( res ){
						
						return null;
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.showActionsHisory = function() {
				return scope.$parent.getHistoryDataDialog.show( "Actions history for: ", 
						scope.scoreId,
						scope.parentNodeId,
						scope.uploadedFileName, "actions")
					.then( function( res ){
						
						return null;
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.editComment = function() {
				return scope.$parent.editTextDialog.show( "Edit comment for: ", scope.parentNodeId, scope.uploadedFileName, scope.scoreId, scope.ngModel.comments )
					.then( function( res ){
					if( res.ok && res.data ) {
						
						if( scope.ngModel.comments != res.data ) {
							scope.changeComment();
						}
						scope.ngModel.comments = res.data;
					} else {
						if( !res.ok ) {
							throw new Error( res.errMsg );
						} else {
							return null;
						}
					}
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.editActions = function() {
				return scope.$parent.editTextDialog.show( "Edit actions for: ", scope.parentNodeId, scope.uploadedFileName, scope.scoreId, scope.ngModel.actions )
					.then( function( res ){
					if( res.ok && res.data ) {
						if( scope.ngModel.actions != res.data ) {
							scope.changeAction();
						}
						scope.ngModel.actions = res.data;
					} else {
						if( !res.ok ) {
							throw new Error( res.errMsg );
						} else {
							return null;
						}
					}
				} )
				.caught( function( err ) {
					setTimeout( function() {
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.showFiles = function() {
				return scope.$parent.getFilesDialog.show( "List", scope.parentNodeId, scope.scoreId, scope.uploadedFileName, scope.readOnly )
				.then( function( res ) {
					if( res.ok && res.data.length == 0 ) {
						scope.changeAction();
					} else {
						if( !res.ok ) {
							throw new Error( res.errMsg );
						} else {
							return null;
						}
					}
				} )
				.caught( function( err ) {
					setTimeout( function() {
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function() {
						scope.$apply();
					}, 200 );
				} )
			};
			scope.addFiles = function() {
				return scope.$parent.uploadFilesDialog.show( "Add files", scope.parentNodeId, scope.uploadedFileName, scope.scoreId )
				.then( function( res ){
					if( res.ok && res.data && res.data.nodeID ) {
						scope.changeAction();
						scope.ngModel.file.fileID = res.data.nodeID;
					} else {
						if( !res.ok ) {
							throw new Error( res.errMsg );
						} else {
							return null;
						}
					}
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.addFile = function() {
				return scope.$parent.uploadFileDialog.show( "Add file", scope.parentNodeId, scope.uploadedFileName, scope.scoreId )
					.then( function( res ){
					if( res.ok && res.data && res.data.nodeID ) {
						scope.isUploaded = true;
						scope.ngModel.file.fileID = res.data.nodeID;
						scope.ngModel.file.fileName = res.data.nodeName;
					} else {
						if( !res.ok ) {
							throw new Error( res.errMsg );
						} else {
							return null;
						}
					}
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.deleteFile = function() {
				scope.messageScope.loading( "Please wait." );
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func": "ppawards.deleteFile",
						"parentID": scope.parentNodeId,
						"nodeID": scope.ngModel.file.fileID,
						"scoreId": scope.scoreId
					}
				} ) )
				.then( function( res ) {
					if( res.ok ) {
						scope.messageScope.close();
						scope.ngModel.file.fileID = null;
						scope.ngModel.file.fileName = "";
					} else {
						scope.messageScope.close();
						throw new Error( res.errMsg )
					}
					scope.messageScope.close();
					return res;
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			angular.element( document ).ready( function() {
				scope.actions = scope.ngModel.actions;
				scope.comments = scope.ngModel.comments;
				var scoresRow = $( "[name='scores-row-" + scope.scoreId + "']" );
				_.forEach( scoresRow, function( chbox ) {
					if( chbox.id == "scores-checkbox-" + scope.scoreId  + "-" + scope.ngModel.score ) {
						$( chbox ).prop( "checked", true );
					}
				} )
				scope.$apply();
			});
		}
	};
} ] )
.directive( "mivqMonitor", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel: '=?',
			scoreId: '=',
			readOnly: '=',
			parentNodeId: '@',
			uploadedFileName: '=',
			messageScope:"=",
			appScope:'=?',
			imgPrefix:"@",
			headerSrc:"@",
			printToPdf:"=?",
			dataChanged: '=?'
		},
		require: 'ngModel',
		templateUrl: "../img/kpopostpreaward/ScoresTab/templates/MIVQ_Monotor.html",
		link: function ( scope, element, attrs, controller ) {
			//Initiate model data
			scope.dataChanged = false;
			scope.data = scope.ngModel
			scope.type = "mivqScore";
			scope.title = scope.ngModel.title;
			scope.contentIsDisabled = scope.ngModel.disabled;
			
			scope.clickScore = function() {
				scope.dataChanged = true;
				setTimeout( function(){
					var maskData = scope.crackMask( scope.scoreMask );
					scope.ngModel.score = ( maskData.ok ) ? maskData.mask : null;
					scope.$apply();
				} );
				scope.$parent.markChangeData( scope.dataChanged );
			};
			scope.makeMask = function ( nMask, mask ) {
				var outMask = {};
				var n;
				for ( n = 0; n <= ( nMask - 1 ); n++ ){
					if ( ( mask & 1 ) != 0 ) {
						outMask[ n.toString() ] = true;
					}	
					mask = mask >> 1;
				}
				return outMask;
			};
			
			scope.crackMask = function( m ) {
				var	mask = 0;
				_.forIn( m, function( val, key ) {
					if( val ){
						mask = mask | ( 1 << key );
					}
				});
				if ( mask == 0 ) {
					return { 'ok' : false, 'mask' : mask };
				} else {
					return { 'ok' : true, 'mask' : mask };
				}
			};
			scope.uploadMoM = function() {
				return scope.$parent.uploadMoMFileDialog.show( "Add MoM File", scope.parentNodeId, scope.uploadedFileName, scope.scoreId )
				.then( function( res ) {
					if( !res ) {
						return;
					}
					if( !res.ok ) {
						throw new Error( res.errMsg );
					} else {
						setTimeout( function(){
							scope.messageScope.alert( "Message", "MoM successfully added.", "message");
						}, 200 );
					}
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.printToPDF = function(){
				
				scope.printToPdf( scope.parentNodeId, scope.scoreId );
			};
			scope.changeComment = function(){
				scope.dataChanged = true;
				scope.$parent.markChangeData( scope.dataChanged );
			};
			scope.changeAction = function(){
				scope.dataChanged = true;
				scope.$parent.markChangeData( scope.dataChanged );
			};
			scope.showCommentsHisory = function() {
				return scope.$parent.getHistoryDataDialog.show( "Comments history for: ", 
						scope.scoreId,
						scope.parentNodeId,
						scope.uploadedFileName, "comments")
					.then( function( res ){
						
						return null;
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.showReportsHisory = function() {
				return scope.$parent.getHistoryReportsDataDialog.show( "Comments history for: ", 
						scope.scoreId,
						scope.parentNodeId,
						scope.uploadedFileName, "comments")
					.then( function( res ){
						
						return null;
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			
			scope.editComment = function() {
				return scope.$parent.editTextDialog.show( "Edit comment for: ", scope.parentNodeId, scope.uploadedFileName, scope.scoreId, scope.ngModel.comments )
					.then( function( res ){
					if( res.ok && res.data ) {
						
						if( scope.ngModel.comments != res.data ) {
							scope.changeComment();
						}
						scope.ngModel.comments = res.data;
					} else {
						if( !res.ok ) {
							throw new Error( res.errMsg );
						} else {
							return null;
						}
					}
				} )
				.caught( function( err ) {
					setTimeout( function() {
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.showFiles = function() {
				return scope.$parent.getFilesDialog.show( "List", scope.parentNodeId, scope.scoreId, scope.uploadedFileName, scope.readOnly )
				.then( function( res ) {
					if( res.ok && res.data.length == 0 ) {
						scope.changeAction();
					} else {
						if( !res.ok ) {
							throw new Error( res.errMsg );
						} else {
							return null;
						}
					}
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.addFiles = function() {
				return scope.$parent.uploadFilesDialog.show( "Add files", scope.parentNodeId, scope.uploadedFileName, scope.scoreId )
				.then( function( res ){
					
					if( res.ok && res.data && res.data.nodeID ) {
						scope.ngModel.file.fileID = res.data.nodeID;
					} else {
						if( !res.ok ) {
							throw new Error( res.errMsg );
						} else {
							return null;
						}
					}
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.addFile = function() {
				return scope.$parent.uploadFileDialog.show( "Add file", scope.parentNodeId, scope.uploadedFileName, scope.scoreId )
					.then( function( res ){
					if( res.ok && res.data && res.data.nodeID ) {
						scope.ngModel.file.fileID = res.data.nodeID;
						scope.ngModel.file.fileName = res.data.nodeName;
					} else {
						if( !res.ok ) {
							throw new Error( res.errMsg );
						} else {
							return null;
						}
					}
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.deleteFile = function() {
				scope.messageScope.loading( "Please wait." );
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func": "ppawards.deleteFile",
						"parentID": scope.parentNodeId,
						"nodeID": scope.ngModel.file.fileID,
						"scoreId": scope.scoreId
					}
				} ) )
				.then( function( res ) {
					if( res.ok ) {
						scope.messageScope.close();
						scope.ngModel.file.fileID = null;
						scope.ngModel.file.fileName = "";
					} else {
						scope.messageScope.close();
						throw new Error( res.errMsg )
					}
					scope.messageScope.close();
					return res;
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			angular.element( document ).ready( function() {
				scope.actions = scope.ngModel.actions;
				scope.comments = scope.ngModel.comments;
				var scoresRow = $( "[name='scores-row-" + scope.scoreId + "']" );
				_.forEach( scoresRow, function( chbox ) {
					if( chbox.id == "scores-checkbox-" + scope.scoreId  + "-" + scope.ngModel.score ) {
						$( chbox ).prop( "checked", true );
					}
				} )
				scope.scoreMask = ( scope.data.score ) ? scope.makeMask( 5, scope.data.score ) : scope.makeMask( 5, 0 );
				scope.$apply();
				
			});
		}
	};
} ] )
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
		templateUrl:	"../img/kpopostpreaward/ScoresTab/templates/uploadFile.html",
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
						
						if (!file.name.endsWith( scope.extension )) {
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
			
			scope.show = function( hTxt, parentNodeId, fileName, scoreId ) {
				scope.parentNodeId = parentNodeId;
				scope.headerText = hTxt + " ( " + fileName + " )";
				scope.fileName = fileName;
				scope.scoreId = scoreId;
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
				formData.append( "scoreId", scope.scoreId );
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
						scope.closeWindow();
						scope.modalScope.close();
						throw new Error( res.errMsg )
					}
					scope.modalScope.close();
					return;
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
.directive( "editBigText", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			readOnly: '=',
			imgPrefix:"@",
			headerText:"@",
			headerSrc:"@",
			extension:"@",
			nameValidator:"@",
			serverFunc:"@",
			messageScope:"=",
			directiveScope:"="
		},
		templateUrl:	"../img/kpopostpreaward/ScoresTab/templates/editText.html",
		require: "ngModel",
		link: function ( scope, element, attrs, controller ) {
			
			scope.eHeight = 600;
			scope.eWidth = 1200;
			scope.uploadDisabled = true;
			scope.directiveScope = scope;
			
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
			
			scope.show = function( hTxt, parentNodeId, fileName, scoreId, text ) {
				scope.parentNodeId = parentNodeId;
				scope.headerText = hTxt + fileName;
				scope.fileName = fileName;
				scope.scoreId = scoreId;
				scope.text = text;
				var dialog	= document.getElementById( scope.id + "_content" );
				$( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );
				setTimeout( function(){scope.$apply();},100 )
				return new Promise( function( resolve, reject ) {
					
					dialog.addEventListener( 'click', function handleButtonClicks( e ) {
						if (	e.target.tagName !== 'IMG' && e.target.tagName !== 'img' &&
								e.target.tagName !== 'INPUT' && e.target.tagName !== 'input'&&
								e.target.tagName !== 'BUTTON' && e.target.tagName !== 'button' &&
								e.target.parentElement.tagName !== 'BUTTON' && e.target.parentElement.tagName !== 'button'
							) {
							return;
						};
						if( e.target.id == scope.id + '_CancelButton' ||
							e.target.parentElement.id == scope.id + '_CancelButton' ||
							e.target.id == scope.id + '_close') {
							scope.closeWindow();
							dialog.removeEventListener('click', handleButtonClicks, false);
							return resolve( { "ok":true, "data": scope.text } );
						};
					});
				} );
			};
			scope.closeWindow = function() {
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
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
		templateUrl:	"../img/kpopostpreaward/ScoresTab/templates/editTaskComment.html",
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
} ] )

.directive( "filesList", ["$compile", "$timeout", function ( $compile, $timeout ) {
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
		templateUrl:	"../img/kpopostpreaward/ScoresTab/templates/filesList.html",
		link: function ( scope, element, attrs, controller ) {
			scope.gv = gv
			scope.eHeight = 600;
			scope.eWidth = 800;
			scope.uploadDisabled = true;
			scope.directiveScope = scope;
			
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
			
			scope.deleteFile = function( nodeID, key ) {
				scope.messageScope.loading( "Please wait." );
				Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func": "ppawards.deleteScoreFile",
						"DataID": nodeID
					}
				} ) )
				.then( function( res ) {
					if( res.ok ) {
						_.find( scope.filesList, function( item ) {
							if( item && item.$$hashKey && item.$$hashKey == key ) {
								_.remove( scope.filesList, item => item.$$hashKey == key );
								return
							}
						} )
					} else {
						scope.messageScope.close();
						throw new Error( res.errMsg )
					}
					scope.messageScope.close();
					return res;
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
			};
			scope.show = function( hTxt, parentNodeId, scoreId, fileName, readOnly ) {
				scope.parentNodeId = parentNodeId;
				scope.readOnly = readOnly;
				scope.headerText = "Files for: " + fileName;
				scope.scoreId = scoreId;
				scope.closed = 0;
				scope.messageScope.loading( "Please wait." );
				Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func": scope.serverFunc,
						"parentID": scope.parentNodeId,
						"scoreId": scope.scoreId
					}
				} ) )
				.then( function( res ) {
					if( res.ok ) {
						scope.filesList = res.data;
					} else {
						
						scope.messageScope.close();
						throw new Error( res.errMsg )
					}
					scope.messageScope.close();
					return res;
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} );
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );
				return new Promise( function( resolve, reject ) {
					scope.eventInterval = window.setInterval( function() {
						if( scope.closed == 1 ) {
							window.clearInterval( scope.eventInterval );
							scope.eventInterval = null;
							scope.closeWindow();
							resolve( { "ok":true, "data": scope.filesList } );
						}
					}, 300 );
				} );
			};
			scope.closeWindow = function() {
				scope.closed = 1;
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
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

.directive( "uploadFiles", ["$compile", "$timeout", function ( $compile, $timeout ) {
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
		templateUrl:	"../img/kpopostpreaward/ScoresTab/templates/uploadFiles.html",
		require: "ngModel",
		link: function ( scope, element, attrs, controller ) {
			
			scope.eHeight = 600;
			scope.eWidth = 1000;
			scope.uploadDisabled = true;
			scope.directiveScope = scope;
			scope.img = gv.img;
			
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
			//( "Add files", scope.parentNodeId, scope.uploadedFileName, scope.scoreId )
			scope.show = function( hTxt, parentNodeId, fileName, scoreId ) {
				
				scope.parentNodeId = parentNodeId;
				scope.headerText = hTxt + " ( " + fileName + " )";
				scope.fileName = fileName;
				scope.scoreId = scoreId;
				
				if( scope.filesDropzone ) {
					scope.filesDropzone.options.params = {"func" : scope.serverFunc, "parentID" : scope.parentNodeId, "scoreID" : scope.scoreId };
					scope.filesDropzone.removeAllFiles();
				} else {
					scope.allFiles = 0;
					scope.previewFilesNode = document.querySelector("#files_template");
					
					scope.previewFilesNode.id = "";
					scope.previewFilesTemplate = scope.previewFilesNode.parentNode.innerHTML;
					scope.previewFilesNode.parentNode.removeChild( scope.previewFilesNode );
					scope.filesDropzone = new Dropzone("#uploadFilesForm", { // Make the whole body a dropzone
						url: gv.urlPrefix,
						parallelUploads: 1,
						createImageThumbnails: false,
						previewTemplate: scope.previewFilesTemplate,
						//``acceptedFiles: ".pdf",
						maxFiles: 150,
						autoProcessQueue: false,
						clickable: "#uploadFilesForm",
						previewsContainer: "#files_preview", // Define the container to display the previews
						params: {"func" : scope.serverFunc, "parentID" : scope.parentNodeId, "scoreID" : scope.scoreId },
						init: function() {
							this.on('success', function( file, res ){
								var ct = file.xhr.getResponseHeader("content-type") || "";
								if (ct.indexOf('html') > -1) {
									scope.modalScope.alert( "Message", "Error dispatching request. You maybe need to log in...", "error");
								}
								if (ct.indexOf( 'json' ) > -1) {
									if( res.ok ) {
										//$( file.previewElement ).css("background","lightgreen");
										$( file.previewElement ).find( ".dz-ok" ).css( 'display', 'block' );
										$( file.previewElement ).find( ".button.cancel" ).css( 'display', 'none' );
										scope.finalParentNodeID = res.data;
									} else {
										
										$(file.previewElement).addClass("dz-error").find( '.error-message' ).text( res.errMsg );
									}
								}
							} );
							this.on("processing", function() {
								scope.modalScope.loading( "Please, wait.");
								this.options.autoProcessQueue = true;
							});
							
							this.on("queuecomplete", function() {
								this.options.autoProcessQueue = false;
							});
							this.on("complete", function( file ) {
								if( this.getUploadingFiles().length === 0 && this.getQueuedFiles().length === 0 ) {
									scope.modalScope.close();
									scope.disabledUploadAll = true;
									scope.disabledNext = false;
									setTimeout( function(){	scope.$apply(); } );
								}
							});
						},
						accept: function(file, done) {
							
							done();
							setTimeout( function(){	scope.$apply(); } );
						}
					} );
					setTimeout( function(){	
						scope.filesDropzone.removeAllFiles();
						scope.$apply();
					} );
				}
				
				$( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );
				var dialog	= document.getElementById( scope.id + "_content" );
				return new Promise( function( resolve, reject ) {
					scope.eventInterval = window.setInterval( function() {
						if( $("#uploadBtn_" + scope.id ).val() != "" ) {
							scope.uploadDisabled = false;
							window.clearInterval( scope.eventInterval );
							scope.eventInterval = null;
							$timeout(function() {
								scope.$apply();
							});
						}
					}, 300 );
					dialog.addEventListener( 'click', function handleButtonClicks( e ) {
						
						if (	e.target.tagName !== 'IMG' && e.target.tagName !== 'img' &&
								e.target.tagName !== 'INPUT' && e.target.tagName !== 'input' &&
								e.target.tagName !== 'BUTTON' && e.target.tagName !== 'button' &&
								e.target.parentElement.tagName !== 'BUTTON' && e.target.parentElement.tagName !== 'button' &&
								e.target.id !== scope.id + "_UploadButton" &&
								e.target.parentElement.id !== scope.id + "_UploadButton"
							) {
							return;
						};
						if ( e.target.id == scope.id + '_UploadButton' || e.target.parentElement.id == scope.id + "_UploadButton") {
							
							return;
						} else {
							scope.closeWindow();
							dialog.removeEventListener('click', handleButtonClicks, false);
							return resolve( { "ok":true, "data":{ "nodeID" : scope.finalParentNodeID } } );
						};
					});
				});
			};
			scope.closeWindow = function() {
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
			};
			
			scope.uploadAll = function(){
				scope.filesDropzone.processQueue();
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