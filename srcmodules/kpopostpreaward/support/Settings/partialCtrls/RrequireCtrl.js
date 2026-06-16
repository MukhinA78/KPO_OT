app.controller( 'Require', function( $scope, $timeout ) {
	gvars.controllerInstances['Require'] = $scope;
	app.controllers['Require'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		gv : gvars,
		wPopUpWindow : null,
		settings: gvars.requireSettings,
		saveSettings : function(){
			if( !$scope.settings ) {
				return true;
			}
			var settings = $.extend( [], $scope.settings );
				_.forEach( settings, function( item ) {
					delete item.$$hashKey
				} );
			var strSettings = encodeURIComponent( JSON.stringify( settings ) );
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gvars.urlPrefix,
				data: {
					"func": "postpreaward.saveRequireSettings",
					"data": strSettings
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					$scope.modalScope.alert( "Message", "Data successfuly saved.", "ok");
				} else {
					$scope.modalScope.close();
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
		},
		init : function() {
			if( !$scope.isInit ) {
				$scope.isInit = true;
				$scope.initData();
			}
		},
		initData : function() {
			
			setTimeout( function() { $scope.$apply(); } );
		}
	}
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$scope.init();
		}
	}, 10 );
} )