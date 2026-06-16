var app = angular.module('App', ['MavAngularDirectives']);
app.directive('maincontent', function ($window) {
	return function (scope, element) {
		var w = angular.element($window);
		scope.getWindowDimensions = function () {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch(scope.getWindowDimensions, function (newValue, oldValue) {
		scope.windowHeight = newValue.h;
		scope.windowWidth = newValue.w;
		scope.style = function () {
			return {
				'width': '100%',
				'height': ( newValue.h - 300 )
			};
		};
		}, true );
		w.bind('resize', function () {
		scope.$apply();
		});
		
		w.bind("load", function(e){
			scope.$apply();
		});
	};
});

app.controller( 'mainCtrl', function( $scope, $timeout ) {
	jQuery.extend($scope, {
		gv:gv,
		selectFolderPopUpWindow:null,
		wPopUpWindow:null,
		eventInterval:null,	
		rootFolderID:null,
		readyCount:0,
		folderCategories:[],
		attributes: [],
		dataForUpdate:[],
		attrsForUpdate:[],
		//
		clearBufferData: function() {
			$scope.modalScope.confirm( "",  "Clear Buffer?", "quest")
			.then( function( res ){
				if ( res ) {
					return $scope.clearBuffer()
				.then( function( res ){
					if( res.ok ) {
						$scope.modalScope.alert( "",  "Buffer is cleared.", "message");
						} else {
							if( res.errMsg ) {
								throw new Error( res.errMsg );
							}
						}
				} )
				}
			} )
			.caught(function( err ){
				$scope.modalScope.alert( "Error",err.message, "error");
			} )
		},
		clearBuffer: function() {
			return Promise.resolve( $.ajax( {
			type: "GET",
			url: gv.url + "/api/v1/kpointegration/clearBuffer",
			headers: {
				OTCSticket: decodeURIComponent( $.cookie('LLCookie'))
			}
		} ) )
		.then( function( res ){
			return res
		} )
		},
		updateMapCell: function( data, iter ) {
			
			var strData = JSON.stringify( data[ iter ] );
			strData = strData.replace(/\[/g, '{');
			strData = strData.replace(/]/g, '}');
			return Promise.resolve( $.ajax({
				type: "POST",			
				url: gv.url + "/api/v1/kpointegration/updateObjectsFromParent",
				headers: {
				OTCSticket: decodeURIComponent( $.cookie('LLCookie'))
			},
			data: {
					'data'	:	strData,
					'attributes': JSON.stringify( $scope.attrsForUpdate ),
					'rootID': $scope.rootFolderID
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					$scope.readyCount += data[ iter ].length;
					$scope.modalScope.loading( "Updated " + $scope.readyCount.toString() + " of " + $scope.count.toString() + " documents" );
					setTimeout(function(){ $scope.$apply(); });
					iter += 1; 			
					if( iter < data.length ) {
						return $scope.updateMapCell( data, iter );
					} else {
						return { "ok":true };
					}
				} else {
					if( res.errMsg ) {
						throw new Error( res.errMsg );
					}
				}
			} )
		},
		update: function() {
			
			if( $scope.rootFolderID ) {
				if( !($scope.attributes.length > 0 ) ) {
					$scope.modalScope.alert("Error", "This node heve't assighed categories.", "error");
					return;
				}
			} else {
				$scope.modalScope.alert("Error", "Root folder is't assign.", "error");
				return;
			}
			if ( !!!$scope.count ) { 
				$scope.modalScope.alert("Error", "Perform a refresh first.", "error");
				return
			}
			
			$scope.modalScope.confirm("", "If you press continue, the process will not be reversible. There will be no opportunity to cancel the operation. If you are not sure and do not understand all the consequences that the continuation of this operation may lead to, then better stop. Continue?", "warning")
			.then( function( ok ){
				if( ok ){
					$scope.modalScope.loading( "Updated " + $scope.readyCount.toString() + " of " + $scope.count.toString() + " documents" );
					$scope.groupArray = _.chunk( $scope.dataForUpdate, ( $scope.dataForUpdate.length / 4 + 1 ) );
					return Promise.map( $scope.groupArray, function( data ){
						return $scope.updateMapCell( data, 0 )
					} )
					.then( function( res ) {
						$scope.modalScope.alert( "",  $scope.count.toString() + " documents successfully updated", "message");
						
						// This block deleted process buffer after update
						//<<
						return $scope.clearBuffer()
						.then( function( res ){
							$scope.modalScope.alert( "",  $scope.count.toString() + " documents successfully updated", "message");
							setTimeout(function(){ $scope.$apply(); });
						} )
						// >>
					} )
					.caught(function( err ){
						$scope.modalScope.alert( "Error",err.message, "error");
					} )
				}
			} )			
		},
		refresh: function(){
			if( $scope.rootFolderID ) {
				if( !($scope.attributes.length > 0 ) ) {
					$scope.modalScope.alert("Error", "This node heve't assighed categories.", "error");
					return;
				}
			} else {
				$scope.modalScope.alert("Error", "Root folder is't assign.", "error");
				return;
			}
			$scope.attrsForUpdate = $.extend(true, [], $scope.attributes );
			var i;
			for( i=0;i<$scope.attrsForUpdate.length; i++){
				delete $scope.attrsForUpdate[i].attributes;
				delete $scope.attrsForUpdate[i].categories;
				delete $scope.attrsForUpdate[i].$$hashKey;
				if( !!!$scope.attrsForUpdate[i].catID || !!!$scope.attrsForUpdate[i].attrID ){
					delete $scope.attrsForUpdate[i]
				}
			}
			if( !!!$scope.attrsForUpdate[0] ){
				$scope.modalScope.alert("Error", "You need to select any attributes.");
				return;
			} 
			$scope.modalScope.loading( "Waiting..." );
			return Promise.resolve( $.ajax({
				type: "GET",				
				url: gv.url + "/api/v1/kpointegration/getChildObjects/" + $scope.rootFolderID, 
				headers: {
				OTCSticket: decodeURIComponent( $.cookie('LLCookie'))
			}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					$scope.dataForUpdate = res.data.data;
					$scope.count = res.data.count;
					$scope.readyCount = 0;
					setTimeout(function(){ $scope.$apply(); });
					$scope.modalScope.close();
				} else {
					if( res.errMsg ) {
						throw new Error( res.errMsg );
					}
				}
			} )
			.caught(function( err ){
				$scope.modalScope.alert( "Error",err.message, "error");
			} )
			.finally( function() {
				setTimeout( function(){ $scope.$apply(); } );
			} )
		},
		getCategoryAttr: function( catID ){
			return Promise.resolve( $.ajax( {
			type: "GET",
			url: gv.url + "/api/v1/kpointegration/GetAttrsOfCategories/" + catID, 
			headers: {
				OTCSticket: decodeURIComponent( $.cookie('LLCookie'))
			}			
		} ) )
		.then( function( res ){
			if( res.ok ) {
				return res.data;
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			throw new Error( ( err.message ) ? err.message:err.responseJSON.error );
			} )
		},
		changeCategory:function( key ){
			var row = _.find( $scope.attributes, { "$$hashKey": key } );
			if( row ) {
				return $scope.getCategoryAttr( row.catID )
				.then( function( res ){
					if( res.OK ){
						row.attributes = res.value;
						setTimeout( function() { $scope.$apply(); } );
					}
				} )
				.caught( function( err ) {
					$scope.modalScope.alert("Error", err.message, "error");
				} )
			}
		},
		addAttribute: function(){
			if( $scope.rootFolderID ) {
				if( $scope.folderCategories.length > 0 ) {
					$scope.attributes.push( {
						categories: $scope.folderCategories,
						attributes:[],
						catID:null,
						attrID:null
					} ) 
				} else {
					$scope.modalScope.alert("Error", "This node heve't assighed categories.", "error");
				}
			} else {
				$scope.modalScope.alert("Error", "Root folder is't assign.", "error");
			}
		},
		deleteAttribute: function( key ) {
			var row = _.find( $scope.attributes, { "$$hashKey": key } );
			if( row ) {
				_.remove( $scope.attributes, { "$$hashKey": key } );
			}
		},
		getFolderCategories: function( folderID ){
			return Promise.resolve( $.ajax( {
			type: "GET",
			url: gv.url + "/api/v1/kpointegration/GetFolderCategories/" + folderID, 
			headers: {
				OTCSticket: decodeURIComponent( $.cookie('LLCookie'))
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				return res.data;
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			throw new Error( ( err.message ) ? err.message:err.responseJSON.error );
			} )
		},
		selectRootFolder: function(){
			return $scope.selectFolder( 700, 600, this, 'Root folder' )
			.then( function( data ){
				var folderID = data.value
				if( folderID ){
					$scope.rootFolderID = folderID;
					return $scope.getFolderCategories( folderID )
					.then( function( catData ){
						$scope.folderCategories = catData;
					} )
					.caught( function( err ) {
						$scope.modalScope.alert("Error", err.message, "error");
					} )
				}
			} )
		},
		selectFolder: function( windowWidth, windowHeight, scope, title ) {
			if( !scope.selectFolderPopUpWindow ) {
				scope.modalScope.loading("");
				var dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
					dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
					screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
					screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
					leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
					toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
				
				scope.wPopUpWindow = window.open( scope.gv.url + "?func=ll&objAction=targetBrowse&headerLabel=" + title + 
						"&selectScreen=%7B0%7D" + 
						"&formname=appForm" + 
						"&fieldprefix=SelectFolderInput", 
						'', 
						'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
				
				return new Promise( function( resolve, reject ) {
					if ( !scope.eventInterval ) {
						scope.eventInterval = window.setInterval( function() {
						
						if ( scope.wPopUpWindow  == null || scope.wPopUpWindow.closed ) {
							window.clearInterval( scope.eventInterval );
							var data= {
								'value':parseInt( $('#SelectFolderInput_ID').val() ),
								'name':$('#SelectFolderInput_PathSaved').val(),
							}
							$('#SelectFolderInput_ID').val( null );
							$('#SelectFolderInput_PathSaved').val( null );
							scope.eventInterval = null;
							scope.wPopUpWindow = null;
							$( "#" + scope.modalScope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
							resolve( data );
						}
						setTimeout( function(){ scope.$apply(); } );
						}, 300 );
					} else {
						$( "#" + scope.modalScope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
						resolve( false );
					}
				});
			} else {
				throw new Error( "Window already open." );
			}
		}
	} );
} )
