app.controller( 'SAPSettingsCtrl', function( $scope, $timeout ) {
	gvars.controllerInstances['SAPSettingsCtrl'] = $scope;
	app.controllers['SAPSettingsCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		gv : gvars,
		commonSettings: gvars.settings,
		SAPSystemList: gvars.SAPSystemList,
		testInputData: [{
			"BUKRS": "1000",
			"BELNR": "5100000021",
			"GJAHR": "2021"
		}],
		testFI: '5100000047',
		testPY:'2023',
		testDates:{
			"DateAddSupporting": new Date().toISOString().split('T')[0],
			"DateFromUser": new Date().toISOString().split('T')[0],
			"DateToTreasury": new Date().toISOString().split('T')[0],
			"DateToArchive": new Date().toISOString().split('T')[0]
		},
		
		settings:{
			
		},
		
		testCall2: function( func, FI, PY, outputName ) {
			
			return $scope.testCallSAP2( {func:func, BUKRS:1000, FI:FI, PY:PY, outputName:outputName} )
		},
		init : function() {
			$scope.initData();
			setTimeout( function() { $scope.$apply(); } );
		},
		
		addNewRow: function() {
			$scope.testInputData.push( {"BUKRS":"1000","BELNR":"","GJAHR":""} );
			$timeout( function() {
				$scope.$apply();
			} );
		},
		delRow: function( key) {
			var row = _.remove( $scope.testInputData, { "$$hashKey":key } );
			setTimeout( function(){ 
				$scope.$apply();
			} )
		},
		testCallSAP2 : function( data ) {
			
			$scope.modalScope.loading( "Please, wait." );
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gvars.url,
				data: {
					"func"	:	"kpofin.testCallSAP2",
					"data": JSON.stringify( data )
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert( "Message", "Success. Answer: " + JSON.stringify( res.SAPreturn ), "message");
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
		
		testCall : function() {
			
			$scope.modalScope.loading( "Please, wait." );
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gvars.url,
				data: {
					"func"	:	"kpofin.testCallSAP",
					"data": JSON.stringify( $scope.testInputData )
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert( "Message", "Success. Answer: " + JSON.stringify( res.SAPreturn ), "message");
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
		testCallDates : function(rfcName, theDate){
			$scope.modalScope.loading( "Please, wait." );
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gvars.url,
				data: {
					"func"	:	"kpofin.testCallSAPDate",
					"rfcName": rfcName,
					"data": JSON.stringify( Object.assign({"theDate": theDate}, $scope.testInputData[0]) )
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert( "Message", "Success. Answer: " + JSON.stringify( res ), "message");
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
						"func"	:	"kpofin.saveSAPSettings",
						"data"	:	JSON.stringify( newObj )
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						$scope.modalScope.alert( "Message", $scope.gv.tr.successfullySaved, "message");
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