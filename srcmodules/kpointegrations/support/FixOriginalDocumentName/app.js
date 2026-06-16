var app = angular.module('updateCategoriesForParentApp', ['MavAngularDirectives']);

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
					 'width': ( newValue.w - 25 ),
					 'height': ( newValue.h - 270 ),
				 };
			};
		}, true);		
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){ 
			scope.$apply();
		});
	};
});
app.controller( 'mainCtrl', function( $scope, $timeout ) {
	
	$scope.Base64 = {
		
		// private property
		_keyStr : "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=",
		
		// public method for encoding
		encode : function (input) {
			var output = "";
			var chr1, chr2, chr3, enc1, enc2, enc3, enc4;
			var i = 0;
			
			input = $scope.Base64._utf8_encode(input);
			
			while (i < input.length) {
				
				chr1 = input.charCodeAt(i++);
				chr2 = input.charCodeAt(i++);
				chr3 = input.charCodeAt(i++);
				
				enc1 = chr1 >> 2;
				enc2 = ((chr1 & 3) << 4) | (chr2 >> 4);
				enc3 = ((chr2 & 15) << 2) | (chr3 >> 6);
				enc4 = chr3 & 63;
				
				if (isNaN(chr2)) {
					enc3 = enc4 = 64;
				} else if (isNaN(chr3)) {
					enc4 = 64;
				}
				
				output = output +
				this._keyStr.charAt(enc1) + this._keyStr.charAt(enc2) +
				this._keyStr.charAt(enc3) + this._keyStr.charAt(enc4);
				
			}
			
			return output;
		},
		
		// public method for decoding
		decode : function (input) {
			var output = "";
			var chr1, chr2, chr3;
			var enc1, enc2, enc3, enc4;
			var i = 0;
			
			input = input.replace(/\\+\\+[++^A-Za-z0-9+/=]/g, "");
			
			while (i < input.length) {
				
				enc1 = this._keyStr.indexOf(input.charAt(i++));
				enc2 = this._keyStr.indexOf(input.charAt(i++));
				enc3 = this._keyStr.indexOf(input.charAt(i++));
				enc4 = this._keyStr.indexOf(input.charAt(i++));
				
				chr1 = (enc1 << 2) | (enc2 >> 4);
				chr2 = ((enc2 & 15) << 4) | (enc3 >> 2);
				chr3 = ((enc3 & 3) << 6) | enc4;
				
				output = output + String.fromCharCode(chr1);
				
				if (enc3 != 64) {
					output = output + String.fromCharCode(chr2);
				}
				if (enc4 != 64) {
					output = output + String.fromCharCode(chr3);
				}
			}
			return output;
		},
		
		// private method for UTF-8 encoding
		_utf8_encode : function (string) {
			string = string.replace(/\r\n/g,"\n");
			var utftext = "";
			
			for (var n = 0; n < string.length; n++) {
				var c = string.charCodeAt(n);
				if (c < 128) {
					utftext += String.fromCharCode(c);
				}
				else if((c > 127) && (c < 2048)) {
					utftext += String.fromCharCode((c >> 6) | 192);
					utftext += String.fromCharCode((c & 63) | 128);
				}
				else {
					utftext += String.fromCharCode((c >> 12) | 224);
					utftext += String.fromCharCode(((c >> 6) & 63) | 128);
					utftext += String.fromCharCode((c & 63) | 128);
				}
			}
			return utftext;
		},
		
		// private method for UTF-8 decoding
		_utf8_decode : function (utftext) {
			var string = "";
			var i = 0;
			var c = c1 = c2 = 0;
			
			while ( i < utftext.length ) {
				
				c = utftext.charCodeAt(i);
				if (c < 128) {
					string += String.fromCharCode(c);
					i++;
				}
				else if((c > 191) && (c < 224)) {
					console.log( 11 ); 
					c2 = utftext.charCodeAt(i+1);
					string += String.fromCharCode(((c & 31) << 6) | (c2 & 63));
					i += 2;
				}
				else {
					c2 = utftext.charCodeAt(i+1);
					c3 = utftext.charCodeAt(i+2);
					string += String.fromCharCode(((c & 15) << 12) | ((c & 63) << 6) | (c & 63));
					i += 3;
				}
			}
			return string;
		}
	};
	$scope.modalScope = null;
	$scope.data = gv.data;
	$scope.iter = 0;
	$scope.count = gv.count;
	$scope.readyCount = 0;
	$scope.groupArray = [];
	$scope.sqlQuery = $scope.Base64.decode( gv.response.query );
	$scope.countDocuments = gv.count;
	$scope.SubType = gv.response.subType;
	$scope.parentID = gv.response.parentID;
	$scope.actionType = "Update";
	$scope.attributes = [];
	
	$scope.addAttributeValue = function(){
		$scope.attributes.push(
			{
				"CatID":null,
				"AttrID":null,
				"AttrType":"Integer",
				"AttrValue":null
			}
		)
	};
	$scope.buildAttrsData = function() {
		var i, attr, res = {}; 
		for ( i = 0; i< $scope.attributes.length; i++ ){
			attr = $scope.attributes[ i ];
			if( attr.CatID && attr.AttrID && attr.AttrValue && !res[attr.CatID] ){
				res[attr.CatID] = {};
			}
			if( attr.CatID && attr.AttrID && 
				attr.AttrValue && res[attr.CatID] && 
				!res[attr.CatID][attr.AttrID] ){
				
				res[attr.CatID][attr.AttrID] = { "type": attr.AttrType, "value": attr.AttrValue};
			}
		}
		return res
	}
	
	$scope.clickTypeAction = function(){
	};
	
	$scope.refresh = function() {
		
		var sqlCodeData = $scope.Base64.encode( $scope.sqlQuery );
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				'func'	:	"kpointegration.GetDataUpdateFixOriginalDocumentName",
				'Query'	:	sqlCodeData,
				'parentID'	:	($scope.parentID)?$scope.parentID:0,
				'SubType'	:	($scope.SubType)?$scope.SubType:-1,
				'RangeCount':	20
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				
				$scope.data = res.dataForUpdate;
				$scope.count = res.count;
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
	};
	
	$scope.clearBuffer =  function() {
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				'func'	:	"kpointegration.clearUpdatedCategoryLog"
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert( "","Buffer cleared.", "message");
				setTimeout(function(){ $scope.$apply(); });
			} else {
				if( res.errMsg ) {
					throw new Error( res.errMsg );
				}
			}
		} )
		.caught(function( err ){
			$scope.modalScope.alert( "Error",err.message, "error");
		} )
	};
	$scope.updateMapCell = function( data, iter ) {
	
		var strData = JSON.stringify( data[ iter ] );
		strData = strData.replace(/\[/g, '{');
		strData = strData.replace(/]/g, '}');
		return Promise.resolve( $.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"kpointegration.UpdateFixOriginalDocumentName",
				'data'	:	strData,
				'type'	:	$scope.actionType,
				'attrsData': JSON.stringify( $scope.buildAttrsData() )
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
	};
	$scope.update = function() {
		$scope.modalScope.loading( "Updated " + $scope.readyCount.toString() + " of " + $scope.count.toString() + " documents" );
		$scope.groupArray = _.chunk( $scope.data, ( $scope.data.length / 3 + 1 ) );
		
		console.log( $scope.groupArray );
		return Promise.map( $scope.groupArray, function( data ){
			return $scope.updateMapCell( data, 0 )
		} )
		.then( function( res ) {
			/*
			return Promise.resolve( $.ajax({
				type: "POST",
				url: urlPrefix,
				data: {
					"func"	:	"kpointegration.clearUpdatedCategoryLog"
				}
			} ) )
			.then( function( res ){
			*/ 
				$scope.modalScope.alert( "",  $scope.count.toString() + " documents successfully updated", "message");
				setTimeout(function(){ $scope.$apply(); });
			//} )
		} )
		.caught(function( err ){
			$scope.modalScope.alert( "Error",err.message, "error");
		} )	
	};
} )
