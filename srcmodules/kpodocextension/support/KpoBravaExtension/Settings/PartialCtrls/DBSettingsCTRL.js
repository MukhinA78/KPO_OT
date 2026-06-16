app.controller( 'DBSettingsCtrl', function( $scope, $timeout ) {
	gv.controllerInstances['DBSettingsCtrl'] = $scope;
	app.controllers['DBSettingsCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gv.tr,
		gv : gv,
		img_pref : gv.imgPrefix,
		isActive : false,
		installDBS : function(){
			$scope.modalScope.confirm( "", "Install all schema for a module?", "quest" )
			.then( function( answer ) {
				if ( answer ) {
					$scope.modalScope.loading( "Please, wait." );
					Promise.resolve(
						$.ajax( { type: 'POST',
							url: gv.urlPrefix,
							data: {
								"func":"kpobrava.installdbs"
							}
					} ) )
					.then( function( res ) {
						if( res.ok ) {
							
							return $scope.initData()
							.then( function( res ) {
								$scope.modalScope.alert( "", "All script successfully installed.", "message" );
							} )
						} else {
							throw new Error( "Error. " + res.errMsg );
						}
					} )
					.caught( function( err ) {
						$scope.modalScope.alert( "Error", err.message, "error" );
					} )
				}
			} )
		},
		
		dropDBS : function(){
			$scope.modalScope.confirm( "", "Drop all schema for a module?", "quest" )
			.then( function( answer ) {
				if ( answer) {
					$scope.modalScope.loading( "Please, wait." );
					Promise.resolve( $.ajax({
						type: 'POST',
						url: gv.urlPrefix,
						data: {
							"func":"kpobrava.dropdbs"
						}
					} ) )
					.then( function( res ){
						if( res.ok ) {
							return $scope.initData()
							.then( function( res ) {
								$scope.modalScope.alert( "", "All script successfully dropped.", "message" );
							} )
						} else {
							throw new Error( "Error. " + res.errMsg );
						}
					})
					.caught( function( err ) {
						$scope.modalScope.alert( "Error", err.message, "error" );
					} )
				}
			} )
		},
		
		runSQLScript : function( name, path ){
			$scope.modalScope.loading( "Please, wait." );
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"kpobrava.runSQLScript",
					"scriptName" : name,
					"scriptsPath" : path
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					return $scope.initData()
					.then( function( res ) {
						$scope.modalScope.close();
					} )
				} else {
					throw new Error( res.errMsg );
				}
			})
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error" );
			} )
			.finally( function() {
				$timeout( () => $scope.$apply() );
			} )
		},
		
		getDBSettings : function() {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"kpobrava.getDBSettings"
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					return Promise.resolve( res.data );
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		init : function() {
			if( !$scope.isInit && $scope.isActive ) {
				$scope.isInit = true;
				$scope.initData()
				.then( function( res ) {
					
					$scope.modalScope.close();
				} )
				.caught( function( err ) {
					
					$scope.modalScope.alert( "Error", err.message, "error" );
				} )
				.finally( function() {
					$timeout( () => $scope.$apply() );
				} )
			}
		},
		
		initData : function() {
			
			return $scope.getDBSettings()
			.then( function( settings ) {
				
				$scope.dbSettings = settings;
				return Promise.resolve( true );
			} )
		}
	}
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$scope.init()
			
		}
	}, 10 );
} )