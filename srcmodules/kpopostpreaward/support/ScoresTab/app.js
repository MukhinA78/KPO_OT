var app = angular.module('scoreApp', ['MavAngularDirectives', 'ScoreDirectives', 'ScoreDirectives2', 'ngSanitize'] );

app.controller( 'mainCtrl', function( $scope, $timeout, $controller ) {
	
	$scope.isWFAdmin = gv.isWFAdmin;
	$scope.imgPrefix = gv.imgPrefix;
	$scope.scoresMap = [];
	$scope.WFStatusButtons = gv.WFStatusButtons;
	$scope.WFStatusData = {};
	$scope.taskComment = "";
	$scope.cartSaved = false;
	$scope.dataCanged = false;
	$scope.readOnly = false;
	$scope.isNegative = false;
	//$scope.mivqScope = {};
	$scope.markChangeData = function( is ) {
		$scope.dataCanged = is;
		setTimeout( function(){ $scope.$apply();} );
	};
	$scope.checkSavingCart = function() {
		
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv.urlPrefix,
			data: {
				"func": "ppawards.checkSavingCart",
				"nodeID": gv.nodeID
			}
		} ) )
		.then( function( res ) {
			if( res.ok ) {
				if( res.data ){
					return true;
				} else {
					throw new Error( "Cart not saved." )
				}
			} else {
				throw new Error( res.errMsg )
			}
		} )
	};
	
	$scope.initiateWF = function() {
		
		$scope.modalScope.confirm("", "Initiate Feedback WF for this document?", "quest" )
		.then( function( res ) {
			if( res ) {
				return $scope.checkSavingCart()
				.then( function( res ) {
					$scope.modalScope.loading( "Please wait." );
					return Promise.resolve( $.ajax( {
						type: "POST",
						url: gv.urlPrefix,
						data: {
							"func": "kpowfextention.InitiateWF",
							"mapID": gv.commonSettings.PAFBMapID,
							"nodeID": gv.nodeID
						}
					} ) )
					.then( function( res ) {
						if( res.ok ) {
							$scope.modalScope.alert( "Message", "WF successfully started.", "ok" )
							.then( function() {
								$scope.init();
							} )
						} else {
							$scope.modalScope.close();
							throw new Error( res.errMsg )
						}
					} );
				} )
			}
		} )
		.caught( function( err ) {
			setTimeout( function(){
				$scope.modalScope.alert( "Message", err.message, "error" );
			}, 200 );
		} )
		.finally( function() {
			setTimeout( function(){
				$scope.$apply();
			}, 200 );
		} );
	};
	
	$scope.editTaskComment = function() {
		var workID = $scope.WFStatusData.WorkID,
			subWorkID = $scope.WFStatusData.SubWorkID,
			taskID = $scope.WFStatusData.TaskID;
		return $scope.editTaskCommentDialog.show( "Task comment: ( " + $scope.WFStatusData.taskTitle + ") ", $scope.WFStatusData.comment, $scope.WFStatusData.commentsHistory )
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
						$scope.WFStatusData.comment = comment;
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
					setTimeout( function(){
						$scope.modalScope.alert( "Message", err.message, "error" );
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						$scope.$apply();
					}, 200 );
				} );
			}
		} )
	};
	
	$scope.getDataForPdf = function( data ){
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv.urlPrefix,
			data: {
				"func": "ppawards.getDataForPdf",
				"parentID": gv.parentNodeID,
				"nodeID": gv.nodeID,
				"cdata": encodeURIComponent( JSON.stringify( data ) )
			}
		} ) )
		.then( function( res ) {
			if( res.ok ) {
				return Promise.resolve( res );
			} else {
				throw new Error( res.errMsg )
			}
		} )
	};
	$scope.runPdfCreator = function( keys ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv.urlPrefix,
			data: {
				"func": "ppawards.runPdfCreator",
				"templateId": gv.commonSettings.docxForPdfTemplateID,
				"convertToPdf ": true,
				"attributes": encodeURIComponent( JSON.stringify(keys) ),
				"nodeID": gv.nodeID
			}
		} ) )
		.then( function( res ) {
			if( res.ok ) {
				return res;
			} else {
				throw new Error( res.errMsg )
			}
		} )
		.caught( function( err ) {
			throw new Error( ( err.message ) ? err.message : "Wrong request. Perhaps service isn't deployed." )
		} )
	};
	$scope.printToPdf = function( parentNodeId, scoreId ) {
		return $scope.selectFpalsDialog.show( parentNodeId, scoreId, gv.ContractNumber )
		.then( function( res ) {
			if( !res.ok ) {
				return Promise.resolve( true );
			}
			$scope.modalScope.loading( "Please wait." );
			return $scope.getDataForPdf( res.data )
			.then( function( res ) {
				if( !res.ok ) {
					throw new Error( res.errMsg );
				}
				return $scope.runPdfCreator( res.data )
				.then( function( res ) {
					
					if( !res.ok ) {
						throw new Error( res.errMsg );
					}
					$scope.modalScope.alert( "success", "Report successfuly created.", "ok" );
					window.open(gv.urlPrefix + '?func=ll&objId=' + res.data + '&objAction=download&viewType=1');
					return Promise.resolve( true );
				} );
			} )
		} )
		.caught( function( err ) {
			setTimeout( function() {
				$scope.modalScope.alert( "Message", err.message, "error" );
			}, 200 );
		} )
		.finally( function() {
			setTimeout( function() {
				$scope.$apply();
			}, 200 );
		} );
		/*
		$scope.modalScope.loading( "Please wait." );
		return $scope.getDataForPdf()
		.then( function( res ) {
			if( res.ok ) {
				return $scope.runPdfCreator( res.data )
				.then( function( res ) {
					
					if( res.ok ) {
						$scope.modalScope.alert( "success", "Report successfuly created.", "ok" );
						window.open(gv.urlPrefix + '?func=ll&objId=' + res.data + '&objAction=download&viewType=1')
						return true;
					} else {
						$scope.modalScope.close();
						throw new Error( res.errMsg );
					}
				} );
			} else {
				$scope.modalScope.close();
				throw new Error( res.errMsg )
			}
		} )
		.caught( function( err ) {
			setTimeout( function() {
				$scope.modalScope.alert( "Message", err.message, "error" );
			}, 200 );
		} )
		.finally( function() {
			setTimeout( function() {
				$scope.$apply();
			}, 200 );
		} );
		*/
	};
	
	$scope.taskDone = function( xAction, Disposition ){
		var workID = $scope.WFStatusData.WorkID,
			subWorkID = $scope.WFStatusData.SubWorkID,
			taskID = $scope.WFStatusData.TaskID;
		$scope.modalScope.loading( "Please wait." );
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv.urlPrefix,
			data: {
				"func": "kpowfextention.taskDone",
				"workID": workID,
				"subWorkID": subWorkID,
				"taskID": taskID,
				"xAction": xAction,
				"Disposition": Disposition
			}
		} ) )
		.then( function( res ) {
			if( res.ok ) {
				$scope.init();
			} else {
				$scope.modalScope.close();
				throw new Error( res.errMsg )
			}
		} )
		.caught( function( err ) {
			setTimeout( function(){
				$scope.modalScope.alert( "Message", err.message, "error" );
			}, 200 );
		} )
		.finally( function() {
			setTimeout( function(){
				$scope.$apply();
			}, 200 );
		} );
	};
	
	$scope.saveScores = function(){
		var lineData = [], copiedData = $.extend( {}, $scope.scoresMap );
		$scope.dataForSave = [];
		_.forEach( copiedData, function( row ) {
			lineData = _.union( lineData, row );
		} );
		var errMsg = "";
		$scope.modalScope.loading( "Please wait." );
		return Promise.map( lineData, function( item ) {
			
			if( ( item.requireCommentForScore.includes( item.score ) )
				&& !( item.comments && item.comments != '' )
				&& ( item.scoreType == 'score' || item.scoreType == 'booleanScore' ) ) {
					
				errMsg = "Comments is required field for ( " + item.uploadedFileName + " ) if score set like ( " + item.requireCommentForScore.toString() + " )";
				throw new Error( errMsg );
			}
			
			if( ( item.requireActionsForScore.includes( item.score ) )
				&& !( item.actions && item.actions != '' )
				&& ( item.scoreType == 'score' || item.scoreType == 'booleanScore' ) ) {
					
				errMsg = "Actions is required field for ( " + item.uploadedFileName + " ) if score set like ( " + item.requireCommentForScore.toString() + " )";
				throw new Error( errMsg );
			}
			
			if( ( item.scoreType == 'booleanScore' || item.scoreType == 'score' )
				&& !item.contentIsDisabled && item.score == null ) {
				
				errMsg = "Score field is required for ( " + item.uploadedFileName + " )";
				throw new Error( errMsg );
			}
			
			if ( item.requireFileForScore.includes( item.score ) 
				&& ( item.scoreType == 'score' || item.scoreType == 'booleanScore' ) ) {
				
				if ( item.file.fileID && item.file.fileID != null ) {
					let fileID;
					if ( typeof item.file.fileID === 'object' &&
						!Array.isArray(item.file.fileID) &&
						item.file.fileID !== null ) {
						fileID = item.file.fileID.nodeID
					} else {
						fileID = item.file.fileID
					}
					
					return $scope.checkExistFilesInFolder( fileID )
					.then( function( ok ) {
						if( !ok ) {
							errMsg = "File is required field for ( " + item.uploadedFileName + " ) if score set like ( " + item.requireFileForScore.toString() + " )";
							throw new Error( errMsg );
						}
						
						$scope.dataForSave.push( {
							score: item.score,
							scoreId: item.scoreId,
							fileID: ( item.file && item.file.fileID ) ? item.file.fileID : null,
							comments: item.comments,
							actions: item.actions
						} );
						
						return true
					} )
					
				} else {
					errMsg = "File is required field for ( " + item.uploadedFileName + " ) if score set like ( " + item.requireFileForScore.toString() + " )";
					throw new Error( errMsg );
				}
			} else {
				$scope.dataForSave.push( {
					score: item.score,
					scoreId: item.scoreId,
					fileID: ( item.file && item.file.fileID ) ? item.file.fileID : null,
					comments: item.comments,
					actions: item.actions
				} );
				return Promise.resolve( true )
			}
			//)
		} )
		.then( function( res ) {
			var jsonData = JSON.stringify( $scope.dataForSave );
			$scope.modalScope.loading( "Please wait." );
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ppawards.saveScoresData",
					"parentID": gv.parentNodeID,
					"nodeID": gv.nodeID,
					"scoresData": jsonData
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					$scope.cartSaved = true;
					$scope.dataCanged = false;
					$scope.modalScope.alert( "Message", "Data successfuly saved.", "ok");
				} else {
					$scope.modalScope.close();
					throw new Error( res.errMsg )
				}
			} )
		} )
		.caught( function( err ) {
			setTimeout( function(){
				$scope.modalScope.alert( "Message", err.message, "error");
			}, 200 );
		} )
		.finally( function() {
			setTimeout( function(){
				$scope.$apply();
			}, 200 );
		} );
	};
	
	$scope.getInitData = function() {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv.urlPrefix,
			data: {
				"func": "ppawards.getScoreTabInitialData",
				"nodeID": gv.nodeID,
				"mapID" : gv.commonSettings.PAFBMapID
			}
		} ) )
		.then( function( res ) {
			if( res.ok ) {
				return res.data
			} else {
				throw new Error( res.errMsg )
			}
		} )
	}
	
	$scope.checkExistFilesInFolder = function( nodeID ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv.urlPrefix,
			data: {
				"func": "ppawards.checkExistFilesInFolder",
				"nodeID": nodeID
			}
		} ) )
		.then( function( res ) {
			if( res.ok ) {
				return ( res.data.length > 0 )
			} else {
				throw new Error( res.errMsg )
			}
		} )
	}
	
	$scope.generateReport = function() {
		$scope.printToPdf( gv.parentNodeID, 0 );
	}
	
	$scope.downloadReport = function() {
		$scope.modalScope.loading( "Please wait." );
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv.urlPrefix,
			data: {
				"func": "ppawards.getReport",
				"nodeID": gv.nodeID
			}
		} ) )
		.then( function( res ) {
			
			if( res.ok ) {
				window.open(gv.urlPrefix + '?func=ll&objId=' + res.data[0].DataID + '&objAction=download&viewType=1');
				$scope.modalScope.close();
			} else {
				throw new Error( res.errMsg )
			}
		} )
		.caught( function( err ) {
			setTimeout( function(){
				$scope.modalScope.alert( "Message", err.message, "error");
			}, 200 );
		} )
		.finally( function() {
			setTimeout( function(){
				$scope.$apply();
			}, 200 );
		} );
	};
	
	$scope.init = function() {
		$scope.modalScope.loading( "Please wait." );
		$scope.scoresMap = [];
		return $scope.getInitData()
		.then( function( res ) {
			if( !res.ok ) {
				throw new Error( res.errMsg );
			}
			
			let data = res.data;
			$scope.readOnly = data.readonly;
			$scope.WFStatusData = {
				"title" : "<b>Workflow status bar</b>",
				"taskTitle": ( !!data.fWFStatusData["Task_Title"] ) ? data.fWFStatusData.Task_Title : "",
				"performer": ( !!data.fWFStatusData["performer"] ) ? data.fWFStatusData.performer : "",
				"comment": ( !!data.fWFStatusData["comment"] ) ? data.fWFStatusData.comment : "",
				"commentsHistory": ( !!data.fWFStatusData["commentsHistory"] ) ? data.fWFStatusData.commentsHistory : "",
				"taskName": ( !!data.fWFStatusData["Map_Title"] ) ? data.fWFStatusData.Map_Title : "",
				"taskStatus": ( !!data.fWFStatusData["Task_status"] ) ? data.fWFStatusData.Task_status : "",
				"dateInitiated": ( !!data.fWFStatusData["DateInitiated"] ) ? moment(data.fWFStatusData.DateInitiated).format('YYYY-MM-DD  HH:mm:ss') : "",
				"WorkID" : data.fWFStatusData.WorkID,
				"SubWorkID" : data.fWFStatusData.SubWorkID,
				"TaskID" : data.fWFStatusData.TaskID,
				"WorkStatus" : data.fWFStatusData.WF_Status,
				"WorkStatusName" : data.fWFStatusData.WF_Status_Name,
				"IsGroupStep" : data.fWFStatusData.IsGroupStep
			}
			$scope.WFStatusButtons = data.fWFStatusButtons;
			_.forEach( data.scoresMap, function( item ) {
				var contentIsDisabled = false;
				
				contentIsDisabled = item.isDisabled || ( $scope.WFStatusData.IsGroupStep == 1 );
				if( !contentIsDisabled ) {
					contentIsDisabled =( gv.POAttrValue && 
							gv.scoreActivitiesObj[ item.ItemID.toString() ] &&
							gv.scoreActivitiesObj[ item.ItemID.toString() ].length > 0 ) ? _.includes( gv.scoreActivitiesObj[ item.ItemID.toString() ], gv.POAttrValue ) : false;
				};
				$scope.scoresMap.push( {
					title:"<b>" + item.ItemID + ": </b>" + "<b>" + item.SectionName + "</b>",
					uploadedFileName: item.SectionName,
					scoreId: item.ItemID,
					comments: ( item.Comments && item.Comments != 'NULL' ) ? decodeURIComponent( item.Comments ) : '',
					actions: ( item.Actions  && item.Actions != 'NULL' ) ? decodeURIComponent( item.Actions ) : '',
					score: ( item.Value !== null ) ? item.Value : ( item.ScoreType == 'score' ) ? null : ( item.ScoreType == 'booleanScore' ) ? null : null ,
					scoreType: item.ScoreType,
					contentIsDisabled: contentIsDisabled,
					requireCommentForScore : ( gv.requireSettings.forComment[ item.ItemID.toString() ] ) ? gv.requireSettings.forComment[ item.ItemID.toString() ] : [],
					requireActionsForScore : ( gv.requireSettings.forComment[ item.ItemID.toString() ] ) ? gv.requireSettings.forComment[ item.ItemID.toString() ] : [],
					requireFileForScore : ( gv.requireSettings.forFile[ item.ItemID.toString() ] ) ? gv.requireSettings.forFile[ item.ItemID.toString() ] : [],
					file:{
						fileID: item.AttachID,
						fileName: ""
					}
				} );
			} );
			
			$scope.scoresMap = _.chunk( $scope.scoresMap, 3 );
			
			var lineData = [], copiedData = $.extend( {}, $scope.scoresMap );
			_.forEach( copiedData, function( row ) {
				lineData = _.union( lineData, row );
			} );
			_.forEach( lineData, function( item ) {
				
				if( ( item.requireCommentForScore.includes( item.score ) ) && ( item.scoreType == 'score' || item.scoreType == 'booleanScore' ) ){
					$scope.isNegative = true;
				}
			} );
			
			$scope.modalScope.close();
			$scope.cartSaved = true; 
			
		} )
		.caught( function( err ) {
			setTimeout( function(){
				$scope.modalScope.alert( "Message", err.message, "error");
			}, 100 );
		} )
		.finally( function() {
			setTimeout( function(){
				$scope.$apply();
			}, 100 );
		} );
	};
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			
			$scope.init();
		}
	}, 10 );
} );