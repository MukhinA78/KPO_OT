app.controller( 'SAPSettingsCtrl', function( $scope, $timeout ) {
	gvars.controllerInstances['SAPSettingsCtrl'] = $scope;
	app.controllers['SAPSettingsCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		gv : gvars,
		commonSettings: gvars.settings,
		SAPSystemList: gvars.SAPSystemList,
		
		settings:{
			
		},
		
		init : function() {
			$scope.initData();
			setTimeout( function() { $scope.$apply(); } );
		},
		
		testCall : function() {
			
			
			$scope.modalScope.loading( "Please, wait." );
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gvars.url,
				data: {
					"func"	:	"postpreaward.testCallSAP",
					"ContractNumber" : $scope.settings.TestContractNumber
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert( "Message", "Success. Answer: " + JSON.stringify( res.data ), "error");
					return null;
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
		},
		saveSettings : function() {
			
			if( $scope.settings ) {
				var item, i;
				
				var newObj = $.extend( true, {}, $scope.settings );
				
				$scope.modalScope.loading( "Please, wait." );
				
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gvars.url,
					data: {
						"func"	:	"postpreaward.saveSAPSettings",
						"data"	:	JSON.stringify( newObj )
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						$scope.modalScope.alert( "Message", "Data successfuly saved.", "message");
						return null;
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
		},
		
		initData : function() {
			$scope.settings = gvars.SAPSettings;
		}
	};
	$timeout(function() {
		$scope = $.extend( $scope, scopeBody);
		$scope.init();
	});
} )