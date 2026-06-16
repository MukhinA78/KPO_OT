app.controller( 'A9030Ctrl', function( $scope, $timeout ) {
	var self = this;
	$scope.isInit = false;
	$scope.modalScope = null;
	gv_vars.controllerInstances['A9030Ctrl'] = $scope;
	$scope.gv = gv_vars; 

	$scope.agentPartialView = $scope.gv.img + 'kpohr/settings/partial_view/agents/agent.html';
	$scope.settings = {};
	$scope.wPopUpWindow = null;
	
	$scope.addFm = function() {
		$scope.settings.fms.push({"sap":null, "rfc":null, "input":null, "result":null, "dbTable":null, "merge":[]});
		var len = $scope.settings.fms.length;
	};
	
	$scope.delFm = function( key ) {
		var fmItem = _.find( $scope.settings.fms, { "$$hashKey": key } );
		if( fmItem ) {
			_.remove( $scope.settings.fms, { "$$hashKey": key } );
			setTimeout( function(){ $scope.$apply(); } );
		}
	};
	
	$scope.testFm = function( key ) {
		var fmItem = _.find( $scope.settings.fms, { "$$hashKey": key } );
		if( fmItem ) {
			alert("TODO");
			setTimeout( function(){ $scope.$apply(); } );
		}
	};
	
	$scope.addMergeRow = function( key ) {
		var fm = _.find( $scope.settings.fms, { "$$hashKey": key } );
		if( fm ) {
			fm.merge.push({
			});
			$timeout(function() {
				$scope.$apply();
			});
		}
	};
	
	$scope.delMergeRow = function( fmKey, mergeKey ) {
		var fm = _.find( $scope.settings.fms, { "$$hashKey": fmKey } );
		if( fm && fm.merge.length > 0 ) {
			_.remove( fm.merge, { "$$hashKey":mergeKey } );
			setTimeout( function(){ 
				$scope.$apply();
			} );
		}
	};
	
	$scope.doSaveAgentSettings = function( d, h, m ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"		:	"sscommon.saveAgentSchedule",
				'agentID'	:	9030,
				'userID'	:	1000,
				'agentName'	:	'KpoHRDictSynchronizationAgent',
				'dayMask'	:	d,
				'hourMask'	:	h,
				'minuteMask':	m,
				'enabled'	:	( $scope.settings.agentEnabled )?1:0
			}
		} ) )
		.then( function( res ) {
			return res;
		} )
	};
	
	$scope.runAgentNow = function() {
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.runDictSyncAgent"
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert( "", "Agent executed successfully, for more info see log DictSyncAgent.txt" );
				return true;
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
	};
	
	$scope.saveSettings = function(){
		if( $scope.settings ) {
			$scope.modalScope.loading( "Waiting..." );
			
			var newObj = $.extend( true, {}, $scope.settings );
			
			if( newObj.DMask ) {
				newObj.DMask = app.crackMask( newObj.DMask ).mask;
			};
			
			if( newObj.HMask ) {
				newObj.HMask = app.crackMask( newObj.HMask ).mask;
			};
			
			if( newObj.MMask ) {
				newObj.MMask = app.crackMask( newObj.MMask ).mask;
			};
			
			return $scope.doSaveAgentSettings( newObj.DMask, newObj.HMask, newObj.MMask )
			.then( function( res ){
				if( res.ok ) {
					return Promise.resolve( $.ajax( {
						type: "POST",
						url: gv_vars.urlPrefix,
						data: {
							"func"	:	"kpohr.saveDictSyncAgentSettings",
							"data"	:	JSON.stringify( newObj )
						}
					} ) )
					.then( function( res ){
						if( res.ok ) {
							$scope.modalScope.alert( "Message", $scope.gv.tr.SuccessfullySaved, "message");
							return null;
						} else {
							throw new Error( res.errMsg );
						}
					} )	
				} else {
					throw new Error( res.errMsg );
				}
			} )		
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
		}
	};
	
	$scope.getSettings = function() {
		
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.getDictSyncAgentSettings"
			}
		} ) )
		.then( function( res ){
			return res
		} )	
	};
	
	$scope.init = function() {
		$scope.modalScope.loading( "Waiting...");
		return $scope.getSettings()
		.then( function( settings ) {
			if( settings.fms  ){
					$scope.modalScope.close();
					$scope.settings = {
						fms:( settings.fms ) ? settings.fms : [],
						agentEnabled:( settings.agentEnabled ) ? true : false,
						// Next three rows need in the describe.
						// Schedule agent data   do't save if no recive all masks.
						// In this case, default values will be stored.
						// Similarly happens, when reading settings.
						DMask : ( settings && settings.DMask ) ? app.makeMask( 7, settings.DMask ) : app.makeMask( 7, 0 ),
						HMask : ( settings && settings.HMask ) ? app.makeMask( 24, settings.HMask ) : app.makeMask( 24, 0 ),
						MMask : ( settings && settings.MMask ) ? app.makeMask( 12, settings.MMask ) : app.makeMask( 12, 0 )
					}
					setTimeout( function() { $scope.$apply(); } );
			} else {
				$scope.modalScope.close();	
				$scope.settings = {
					fms:( settings.fms ) ? settings.fms : [],
					DMask : ( settings && settings.DMask ) ? app.makeMask( 7, settings.DMask ) : app.makeMask( 7, 0 ),
					HMask : ( settings && settings.HMask ) ? app.makeMask( 24, settings.HMask ) : app.makeMask( 24, 0 ),
					MMask : ( settings && settings.MMask ) ? app.makeMask( 12, settings.MMask ) : app.makeMask( 12, 0 )
				}
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Message", err.message, "error");
		} )
	};
} );