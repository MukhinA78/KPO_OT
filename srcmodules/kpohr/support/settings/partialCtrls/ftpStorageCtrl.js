app.controller( 'FTPStorageCtrl', function( $scope, $timeout ) {
	var self = this;
	$scope.isInit = false;
	gv_vars.controllerInstances['FTPStorageCtrl'] = $scope;
	$scope.gv = gv_vars; 
	$scope.saveFtpStorageSettings = function() {
		var dataToSave = {
			"in": $scope.FTP_In,
			"out": $scope.FTP_Out,
			"inFile": $scope.FTP_In_File,
			"outFile": $scope.FTP_Out_File
		};
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.saveFTPStorageSettings",
				"data" : JSON.stringify( dataToSave )
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				setTimeout( function() { 
					$scope.modalScope.alert( "", "Data successfully saved." );
				} );
			} else {
				throw new Error( res.errMsg );
			}
		} )	
		.caught( function( err ) {
			setTimeout( function() {
				$scope.modalScope.alert( "Error", err.message );
			} );
		} )
		.finally( function() {
			setTimeout( function(){ 
				$scope.$apply();
			} );
		} )
	};
	
	$scope.init = function() {
		if( !$scope.isInit ) {
			$scope.isInit = true;
			$scope.modalScope.loading( "Waiting..." );
			return Promise.resolve( $.ajax({
				type: "POST",
				url	: gv_vars.urlPrefix,
				data: {
					"func"	:	"kpohr.getFTPStorageSettings"
				}
			}) )
			.then( function( res ){
				if( res.ok ) {
					$scope.FTP_Out = res.data.out;
					$scope.FTP_In = res.data.in;
					$scope.FTP_Out_File = res.data.outFile;
					$scope.FTP_In_File = res.data.inFile;
					setTimeout( function(){ 
						$scope.$apply();
						$scope.modalScope.close();
					} );
				} else {
					throw new Error( res.errMsg );
				}
			} )	
			.caught( function( err ) {
				setTimeout( function() { 
					$scope.modalScope.alert( "Error", err.message );
				} );
			} )
		}
	}
	
	$scope.initInterval = window.setInterval(() => {
		if($scope.modalScope && $scope.modalScope.loading) {
			window.clearInterval($scope.initInterval);
			
			$scope.init();
		}
	}, 10);
});