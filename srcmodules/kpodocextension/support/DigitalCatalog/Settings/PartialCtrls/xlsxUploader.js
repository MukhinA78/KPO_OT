app.controller( 'XLSXUploaderCtrl', function( $scope, $timeout, Model, SettingsModel ) {
	gv.controllerInstances['XLSXUploaderCtrl'] = $scope;
	app.controllers['XLSXUploaderCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gv.tr,
		gv : gv,
		model : new Model(),
		settings:{
			compliances:[],
			disciplineLetters:[],
			lightingsRules:[],
			contractors:{
				DictionaryID:null,
				DictionaryTableName:null,
				CurrentPrimaryKey:null
			},
			contracts:{
				DictionaryID:null,
				DictionaryTableName:null,
				CurrentPrimaryKey:null
			},
			projects:{
				DictionaryID:null,
				DictionaryTableName:null,
				CurrentPrimaryKey:null
			},
			dependency:{
				DictionaryID:null,
				DictionaryTableName:null,
				CurrentPrimaryKey:null,
				PONumField:null,
				ProjectNameField:null,
				RefTableName:null
			}
		},
		
		settingsModel : new SettingsModel(),
		existsDictionaries: gv.existsDictionaries,
		projectDepDictFields:[],
		
		selectGroup : function( key, inArray, varName ) {
			return app.controllers.mainCtrl.selectGroup( key, inArray, varName, $scope )
		},
		
		addCompliance: function( obj ) {
			$scope.settings.compliances.push( {
				"name" : null,
				"column" : null
			} );
			$timeout( () => $scope.$apply() );
		},
		
		addDisciplineLetter: function( obj ) {
			$scope.settings.disciplineLetters.push( {
				"id" : null,
				"value" : null
			} );
			$timeout( () => $scope.$apply() );
		},
		
		addLightingRule: function( obj ) {
			$scope.settings.lightingsRules.push( {
				"order" : null,
				"rule" : null
			} );
			$timeout( () => $scope.$apply() );
		},
		
		prepareData: function( obj ) {
			
			obj.DDMFillingWFMapID = ( obj.DDMFillingWFMapID ) ? parseInt( obj.DDMFillingWFMapID ) : 0;
			obj.DDMFillingControllerWFMapID = ( obj.DDMFillingControllerWFMapID ) ? parseInt( obj.DDMFillingControllerWFMapID ) : 0;
			obj.headerRowIndex = ( obj.headerRowIndex ) ? parseInt( obj.headerRowIndex ) : 0;
			obj.contractors.DictionaryID = ( obj.contractors.DictionaryID ) ? parseInt( obj.contractors.DictionaryID ) : 0;
			obj.contracts.DictionaryID = ( obj.contracts.DictionaryID ) ? parseInt( obj.contracts.DictionaryID ) : 0;
			obj.projects.DictionaryID = ( obj.projects.DictionaryID ) ? parseInt( obj.projects.DictionaryID ) : 0;
			obj.dependency.DictionaryID = ( obj.dependency.DictionaryID ) ? parseInt( obj.dependency.DictionaryID ) : 0;
			
			obj.approversGroupID = ( obj.approversGroupID ) ? parseInt( obj.approversGroupID ) : 0;
			obj.approversGroupName = ( obj.approversGroupName ) ? obj.approversGroupName :'';
			
			obj.reviewersGroupID = ( obj.reviewersGroupID ) ? parseInt( obj.reviewersGroupID ) : 0;
			obj.reviewersGroupName = ( obj.reviewersGroupName ) ? obj.reviewersGroupName :'';
			
			for( i = 0; i < obj.compliances.length; i++ ){
				if( obj.compliances[ i ][ '$$hashKey' ] ) {
					delete obj.compliances[ i ][ '$$hashKey' ];
				}
			}
			
			for( i = 0; i < obj.disciplineLetters.length; i++ ){
				if( obj.disciplineLetters[ i ][ '$$hashKey' ] ) {
					delete obj.disciplineLetters[ i ][ '$$hashKey' ];
				}
			}
			
			for( i = 0; i < obj.lightingsRules.length; i++ ){
				if( obj.lightingsRules[ i ][ '$$hashKey' ] ) {
					delete obj.lightingsRules[ i ][ '$$hashKey' ];
				}
			}
			
			return obj
		},
		
		saveSettings : function() {
			
			if( $scope.settings ) {
				
				var newObj = $.extend( true, {}, $scope.settings );
				
				newObj = $scope.prepareData( newObj );
				
				$scope.modalScope.loading( "Please, wait." );
				
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"	:	"ddcatalog.saveXLSXUploaderSettings",
						"data"	:	JSON.stringify( newObj )
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						$scope.modalScope.alert( "Message", "Settings successpylly saved.", "message");
						return null;
					} else {
						throw new Error( res.errMsg );
					}
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
				.finally( function() {
					$timeout( () => $scope.$apply() );
				} )
			}
		},
		changeDictionaryValue: function( obj, val ) {
			$scope.modalScope.loading( "Please, wait." );
			return $scope.model.getCurrentDictionaryStructure( val )
			.then( function( res ) {
				if( !res.OK ) {
					throw new Error( res.errMsg );
				}
				if( val == $scope.settings.dependency.DictionaryID ){
					$scope.settings.dependency.RefTableName = res.value.Type.refTableName[0];
					$scope.projectDepDictFields = res.value.CurrentDictionaryAttrs;
				}
				obj["DictionaryTableName"] = res.value.HeaderData["_en_US"].TableName;
				obj["CurrentPrimaryKey"] = res.value.HeaderData["_en_US"].pK;
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$scope.isInit = false;
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				$timeout( () => $scope.$apply() );
			} )
		},
		openUploader : function() {
			
			window.location.href="/otcs/cs.exe?func=ddcatalog.XLSXUploader";
		},
		initData : function() {
			return $scope.getSettings()
			.then( function( settings ) {
				
				if( !settings.compliances ) {
					settings[ "compliances" ] = [];
				}
				
				if( !settings.disciplineLetters ) {
					settings[ "disciplineLetters" ] = [];
				}
				
				if( !settings.lightingsRules ) {
					settings[ "lightingsRules" ] = [];
				}
				
				if( !settings.dependency ) {
				settings[ "dependency" ] = {
						DictionaryID:null,
						DictionaryTableName:null,
						CurrentPrimaryKey:null,
						PONumField:null,
						ProjectNameField:null,
						RefTableName:null
					}
				}
				$scope.settings = settings;
				
				if( settings.dependency.DictionaryID ) {
					return $scope.model.getCurrentDictionaryStructure( settings.dependency.DictionaryID )
					.then( function( res ) {
						if( !res.OK ) {
							throw new Error( res.errMsg );
						}
						
						$scope.projectDepDictFields = res.value.CurrentDictionaryAttrs;
						$scope.settings.dependency.RefTableName = res.value.Type.refTableName[0];
					} )
				}
				return true;
			} )
		},
		init : function() {
			if( !$scope.isInit && $scope.isActive ) {
				$scope.isInit = true;
				$scope.modalScope.loading( "Please, wait." );
				$scope.initData()
				.then( function( res ) {
					$scope.modalScope.close();
				} )
				.caught( function( err ) {
					$scope.isInit = false;
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
				.finally( function() {
					$timeout( () => $scope.$apply() );
				} )
			}
		},
		getSettings : function() {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.getXLSXUploaderSettings"
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					return Promise.resolve( res.data );
				} else {
					throw new Error( res.errMsg );
				}
			} )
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