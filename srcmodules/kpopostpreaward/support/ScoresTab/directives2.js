angular.module( "ScoreDirectives2", ["ng"] )

.directive( "selectFpals", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			imgPrefix:"@",
			headerText:"@",
			headerSrc:"@",
			extension:"@",
			nameValidator:"@",
			serverFunc:"@",
			messageScope:"=",
			directiveScope:"="
		},
		templateUrl:	"../img/kpopostpreaward/ScoresTab/templates/selectFpals.html",
		link: function ( scope, element, attrs, controller ) {
			scope.gv = gv;
			scope.eHeight = 600;
			scope.eWidth = 800;
			scope.uploadDisabled = true;
			scope.directiveScope = scope;
			scope.initHeaderText = scope.headerText;
			scope.fpals = [];
			scope.contractOwner = {};
			scope.closed = 0;
			scope.data = { contractOwner:null, fpals:[] };
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			
			scope.modalBlockContent = function(eHeight, eWidth){
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			scope.selectAll = function() {
				_.forEach( scope.fpals, function( fpal ) {
					fpal.checked = true;
				} );
				setTimeout( function(){
					scope.$apply();
				}, 200 );
			};
			scope.createPDF = function() {
				var selectedFpals = [];
				var newObjFPals = $.extend( true, [], scope.fpals );
				_.forEach( newObjFPals, function( fpal ) {
					if( fpal.checked ){
						delete fpal.$$hashKey;
						delete fpal.checked;
						selectedFpals.push( fpal );
					}
				} );
				scope.data.fpals = selectedFpals;
				scope.data.contractOwner = scope.contractOwner;
				scope.ok = true;
				scope.closed = 1;
			};
			scope.getFPALSVendorData = function( contractNumber ) {
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func": scope.serverFunc,
						"contractNumber": contractNumber
					}
				} ) )
				.then( function( res ) {
					return Promise.resolve( res );
				} )
			};
			scope.show = function( parentNodeId, scoreId, conNumber ) {
				scope.closed = 0;
				scope.ok = false;
				scope.messageScope.loading( "Please wait." );
				scope.getFPALSVendorData( conNumber )
				.then( function( res ) {
					if( res.ok ) {
						scope.messageScope.close();
						scope.fpals = res.data.fpals;
						scope.contractOwner = res.data.conOwner;
						scope.headerText = scope.initHeaderText + " <b class='blueColor'> ( Contract Owner: " + scope.contractOwner.Name+ " )</b>"
					} else {
						throw new Error( res.errMsg )
					}
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} )
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );
				return new Promise( function( resolve, reject ) {
					scope.eventInterval = window.setInterval( function() {
						if( scope.closed == 1 ) {
							window.clearInterval( scope.eventInterval );
							scope.eventInterval = null;
							return resolve ( scope.closeWindow() );
						}
					}, 300 );
				} );
			};
			scope.closeWindow = function() {
				scope.closed = 1;
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
				return Promise.resolve( { "ok":scope.ok, "data": scope.data } );
			};
			angular.element( document ).ready( function() {
				$( '#' + scope.id + '_content' ).draggable( { handle:'.popup_block_header_text' } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
} ] )
.directive( "historyData", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			imgPrefix:"@",
			headerText:"@",
			headerSrc:"@",
			extension:"@",
			nameValidator:"@",
			serverFunc:"@",
			messageScope:"=",
			directiveScope:"="
		},
		templateUrl:	"../img/kpopostpreaward/ScoresTab/templates/historyList.html",
		link: function ( scope, element, attrs, controller ) {
			scope.gv = gv
			scope.eHeight = 600;
			scope.eWidth = 800;
			scope.uploadDisabled = true;
			scope.directiveScope = scope;
			
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			
			scope.modalBlockContent = function(eHeight, eWidth){
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			scope.showComment = function( comment ) {
				if( comment ) {
					scope.messageScope.alert( "Comment", comment, "");
				}
			};
			scope.show = function( hTxt, scoreId, parentNodeId, fileName, type ) {
				scope.headerText = hTxt + fileName;
				scope.scoreId = scoreId;
				scope.parentNodeId = parentNodeId;
				scope.closed = 0;
				scope.messageScope.loading( "Please wait." );
				Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func": scope.serverFunc,
						"parentID": parentNodeId,
						"scoreId": scoreId,
						"dateType": type
					}
				} ) )
				.then( function( res ) {
					if( res.ok ) {
						_.forEach( res.data, function( r ) {
							r.EditDate = moment( r.EditDate ).format('YYYY-MM-DD  HH:mm:ss');
							r.Data = decodeURIComponent( r.Data );
							r.rawData = r.Data;
							if( r.Data && r.Data.length > 400 ) {
								
								r.Data = r.Data.slice(0, 400) + " ...";
							}
						} );
						scope.historyList = res.data;
					} else {
						
						scope.messageScope.close();
						throw new Error( res.errMsg )
					}
					scope.messageScope.close();
					return res;
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} );
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );
				return new Promise( function( resolve, reject ) {
					scope.eventInterval = window.setInterval( function() {
						if( scope.closed == 1 ) {
							window.clearInterval( scope.eventInterval );
							scope.eventInterval = null;
							return scope.closeWindow();
						}
					}, 300 );
				} );
			};
			scope.closeWindow = function() {
				scope.closed = 1;
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
				return Promise.resolve( { "ok":true, "data": scope.text } );
			};
			angular.element( document ).ready( function() {
				$( '#' + scope.id + '_content' ).draggable( { handle:'.popup_block_header_text' } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
} ] )
.directive( "historyReportsData", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			imgPrefix:"@",
			headerText:"@",
			headerSrc:"@",
			extension:"@",
			nameValidator:"@",
			serverFunc:"@",
			messageScope:"=",
			directiveScope:"="
		},
		templateUrl:	"../img/kpopostpreaward/ScoresTab/templates/historyReportsList.html",
		link: function ( scope, element, attrs, controller ) {
			scope.gv = gv
			scope.eHeight = 600;
			scope.eWidth = 800;
			scope.uploadDisabled = true;
			scope.directiveScope = scope;
			
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			
			scope.modalBlockContent = function(eHeight, eWidth){
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			
			scope.show = function( hTxt, scoreId, parentNodeId, fileName, type ) {
				scope.headerText = hTxt + fileName;
				scope.scoreId = scoreId;
				scope.parentNodeId = parentNodeId;
				scope.closed = 0;
				scope.messageScope.loading( "Please wait." );
				Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func": scope.serverFunc,
						"parentID": parentNodeId
					}
				} ) )
				.then( function( res ) {
					if( res.ok ) {
						scope.historyList = res.data;
					} else {
						
						scope.messageScope.close();
						throw new Error( res.errMsg )
					}
					scope.messageScope.close();
					return res;
				} )
				.caught( function( err ) {
					setTimeout( function(){
						scope.messageScope.alert( "Message", err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){
						scope.$apply();
					}, 200 );
				} );
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );
				return new Promise( function( resolve, reject ) {
					scope.eventInterval = window.setInterval( function() {
						if( scope.closed == 1 ) {
							window.clearInterval( scope.eventInterval );
							scope.eventInterval = null;
							return scope.closeWindow();
						}
					}, 300 );
				} );
			};
			scope.closeWindow = function() {
				scope.closed = 1;
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
				return Promise.resolve( { "ok":true, "data": scope.text } );
			};
			angular.element( document ).ready( function() {
				$( '#' + scope.id + '_content' ).draggable( { handle:'.popup_block_header_text' } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
} ] );