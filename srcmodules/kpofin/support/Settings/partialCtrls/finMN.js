app.controller( 'FinMNCtrl', function( $scope, $timeout ) {
	gvars.controllerInstances['FinMNCtrl'] = $scope;
	app.controllers['FinMNCtrl'] = $scope;
	var self = this;
	$scope.isInit = false;
	$scope.gv = gvars; 
	
	$scope.agentID = 9035;
	$scope.agentPartialView = $scope.gv.img + 'kpofin/settings/partialViews/agents/agent.html';
	
	$scope.runAgentNow = function() {
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gvars.url,
			data: {
				"func"		:	"kpofin.runAgentNow"
			}
		} ) )
		.then( function( res ) {
			if( !res.ok ) {
				throw new Error( res.errMsg )
			}
			
			$scope.modalScope.alert( "", res.value, "");
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function() {
			setTimeout( function() { $scope.$apply(); } );
		} )
	}
	$scope.doSaveAgentSettings = function( d, h, m ) {
		
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gvars.url,
			data: {
				"func"		:	"sscommon.saveAgentSchedule",
				'agentID'	:	$scope.agentID,
				'userID'	:	1000,
				'agentName'	:	'KPOFINMN_Archive_agent',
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
	
	$scope.saveSettings = function() {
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
					$scope.modalScope.close();
					if( newObj.DMask ) {
						delete newObj.DMask;
					}
					if( newObj.HMask ) {
						delete newObj.HMask;
					}
					if( newObj.MMask ) {
						delete newObj.MMask;
					}
					return Promise.resolve( $.ajax( {
						type: "POST",
						url: gvars.url,
						data: {
							"func"	:	"kpofin.saveMNSettings",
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
			url: gvars.url,
			data: {
				"func"	:	"kpofin.getFinMNSettings"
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
			$scope.modalScope.close();
			$scope.settings = {
				sourceFolderID:( settings.sourceFolderID ) ? settings.sourceFolderID : "",
				idCategoryCD:( settings.idCategoryCD ) ? settings.idCategoryCD : "",
				idCategoryBW:( settings.idCategoryBW ) ? settings.idCategoryBW : "",
				idAttrStatus:( settings.idAttrStatus ) ? settings.idAttrStatus : "",
				idAttrYear:( settings.idAttrYear ) ? settings.idAttrYear : "",
				idAttrFI:( settings.idAttrFI ) ? settings.idAttrFI : "",
				strAttrStatus:( settings.strAttrStatus ) ? settings.strAttrStatus : "",
				logEnabled:( settings.logEnabled ) ? settings.logEnabled : "",
				logErrorsOnly:( settings.logErrorsOnly ) ? settings.logErrorsOnly : "",
				attrs:( settings.attrs ) ? settings.attrs : "",
				agentEnabled : !!( settings.agentEnabled ),
				DMask : ( settings && settings.DMask ) ? app.makeMask( 7, settings.DMask ) : app.makeMask( 7, 0 ),
				HMask : ( settings && settings.HMask ) ? app.makeMask( 24, settings.HMask ) : app.makeMask( 24, 0 ),
				MMask : ( settings && settings.MMask ) ? app.makeMask( 12, settings.MMask ) : app.makeMask( 12, 0 )
			}
			
			setTimeout( function() {
				$scope.$apply(); 
			} );
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Message", err.message, "error" );
		} )
		.finally( function() {
			setTimeout( function() { $scope.$apply(); } );
		} )
	}
} );