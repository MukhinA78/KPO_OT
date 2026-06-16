app.controller( 'A9036Ctrl', function( $scope, $timeout ) {
	var self = this;
	$scope.isInit = false;
	$scope.agentPartialView = $scope.gv.img + 'kpohr/settings/partial_view/agents/agent.html';
	gv_vars.controllerInstances['A9036Ctrl'] = $scope;
	$scope.gv = gv_vars; 
	
	$scope.doSaveAgentSettings = function( d, h, m ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"		:	"sscommon.saveAgentSchedule",
				'agentID'	:	9036,
				'userID'	:	1000,
				'agentName'	:	'HR_UpdatePermissionsFromOrgChartChanges',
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
		
		if( newObj.templates && newObj.templates.length > 0 ) {
			_.forEach( newObj.templates, function( t ) {
				
				if( t['$$hashKey'] ) {
					delete t['$$hashKey'];
				}
			} );
		};
		
		return $scope.doSaveAgentSettings( newObj.DMask, newObj.HMask, newObj.MMask )
		.then( function( res ){
			if( res.ok ) {
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv_vars.urlPrefix,
					data: {
						"func"	:	"kpohr.saveUpdatePermissionsFromOrgChartSettings",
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
	};
	
	$scope.getSettings = function() {
		
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.getUpdatePermissionsFromOrgChartChangesAgent"	
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				return res.settings
			} else {
				throw new Error( res.errMsg );
			}
		} )	
	};
	
	$scope.init = function() {
		$scope.modalScope.loading( "Waiting...");
		return $scope.getSettings()
		.then( function( settings ) {
			
			$scope.settings = {
					purgeQueue: ( "purgeQueue" in settings ) ? settings.purgeQueue : true,
					debugMode: ( "debugMode" in settings ) ? settings.debugMode : true,
					agentEnabled:( settings.agentEnabled ) ? true : false, 
					DMask : ( settings && settings.DMask ) ? app.makeMask( 7, settings.DMask ) : app.makeMask( 7, 0 ),
					HMask : ( settings && settings.HMask ) ? app.makeMask( 24, settings.HMask ) : app.makeMask( 24, 0 ),
					MMask : ( settings && settings.MMask ) ? app.makeMask( 12, settings.MMask ) : app.makeMask( 12, 0 )
			};
			$scope.modalScope.close();
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Message", err.message, "error");
		} ) 
		.finally( function() {
			setTimeout( function() { $scope.$apply(); } );
		} )
	};
	$scope.runAgentNow = function() {
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: gv_vars.urlPrefix,
			data:{
				"func":"kpohr.runUpdatePermissionsFromOrgChartChangesAgent"
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert( "", "Agent successfully finished." );
				return true;
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			setTimeout( function() {
				$scope.modalScope.alert( "Error", err.message, "error" );
			} );
		} )
	};
} );