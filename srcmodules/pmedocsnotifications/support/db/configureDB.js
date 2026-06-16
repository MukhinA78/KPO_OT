app.controller( 'commandCtrl', function($scope, $http, $q ) {
	$scope.installDBS = function( scope ){
		return scope.modalScope.confirm("", gv.InstallDB, "quest" )
		.then( function( res ) {
			if( !res ){
				return
			};
			$scope.modalScope.loading( "Please, wait." );
			var params = {
				'func':'pmenotif.installdbs'
			};
			return Promise.resolve(
				jQ.ajax({
					type: 'POST',
					url: urlPrefix,
					data: params
			}) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.close();
					return scope.modalScope.alert( "",gv.installSuccess, "message" )
					.then( function() {
						window.location.reload();
					} )
				} else {
					throw new Error( res.errMsg );
				}
			})
		} )
		.caught( function( err ) {
			scope.modalScope.alert("Error",err.message, "error" )
		} )
	};
	
	$scope.dropDBS = function( scope ){
		return scope.modalScope.confirm("", gv.DropDB,"quest" )
		.then( function( res ) {
			if( !res ){
				return
			};
			var params = {
				'func':'pmenotif.dropdbs'
			};
			$scope.modalScope.loading( "Please, wait." );
			Promise.resolve(
				jQ.ajax({
					type: 'POST',
					url: urlPrefix,
					data: params
			}) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.close();
					return scope.modalScope.alert( "",gv.dropSuccess, "message" )
					.then( function() {
						window.location.reload();
					} )
				} else {
					throw new Error( res.errMsg );
				}
			})
			.caught( function( err ) {
				scope.modalScope.alert("Error",err.message, "error" );
			})
		} );
	}
});



/*

app.controller('customersCtrl', function( $scope, $timeout ) {
	$scope.names = dbData.data;
	$scope.scriptsPath = dbData.scriptsFolderPath;
	$scope.runScriptObject = function( scriptName, scriptsPath, obj  ){
		var params = {
			'func'			:'sscommon.runSQLScript',
			'scriptName'	: scriptName,
			'scriptsPath'	: scriptsPath
		}
		Promise.resolve(
			$.ajax({
				type: 'POST',
				url: urlPrefix,
				data: params
		}) )
		.then( function( data ){
			if( data.OK ) {
				window.location.reload();
			} else {
				throw new Error( data.errMsg );
			}
		})
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error" )
			.then( function( res ) {
				window.location.reload();
			} )
		})
	};
	$scope.pmedocsnotifications_installDBS = function(){
		$scope.modalScope.confirm( "Warning", PMEDOCSNOTIFICATIONS_GV.InstallDB, "quest" )
		.then( function( answer ) {
			if (answer){
				var params = {
					'func':'pmenotif.installdbs'
				};
				Promise.resolve(
					$.ajax({
						type: 'POST',
						url: PMEDOCSNOTIFICATIONS_GV.urlPrefix,
						data: params
				}) )
				.then( function( res ){
					if( res.ok ) {
						$scope.modalScope.alert( "Message", PMEDOCSNOTIFICATIONS_GV.installSuccess, "message" )
						.then( function( res ) {
							window.location.reload();
						} )
					} else {
						throw new Error( res.errMsg );
					}
				})
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error" )
					.then( function( res ) {
						window.location.reload();
					} )
				})
			}
		} )
	}
	$scope.pmedocsnotifications_dropDBS = function(){
		$scope.modalScope.confirm( "Warning", PMEDOCSNOTIFICATIONS_GV.DropDB, "quest" )
		.then( function( answer ) {
			if ( answer ) {
				var params = {
					'func':'pmenotif.dropdbs'
				};
				Promise.resolve(
					$.ajax({
						type: 'POST',
						url: PMEDOCSNOTIFICATIONS_GV.urlPrefix,
						data: params
				}) )
				.then( function( res ){
					if( res.ok ) {
						$scope.modalScope.alert( "Message", PMEDOCSNOTIFICATIONS_GV.dropSuccess, "message" )
						.then( function( res ) {
							window.location.reload();
						} )						
					} else {
						throw new Error( res.errMsg );
					}
				})
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error" )
					.then( function( res ) {
						window.location.reload();
					} )
				})
			}
		} )
	} 
})*/