var app = angular.module('logApp', ['MavAngularDirectives']);
app.controller('logCtrl', function($scope, $timeout ) {
	$scope.dataRecords = dataRecords;
	$scope.countRecords = 0;
	$scope.countRecordOnPage = countRecordOnPage;
	$scope.countRecords = countRecords;
	$scope.currentPage = currentPage;
	$scope.pageCount = pageCount;
	$scope.docNameFilter = "";
	$scope.dateTo = "";
	$scope.dateFrom = "";
	$scope.pageOfStr = $scope.currentPage + "/" + $scope.pageCount;
	$scope.markAllRows = false;
	
	$scope.markAll = function(){
		_.forEach( $scope.dataRecords, function( row ) {
			row.selected = $scope.markAllRows;
		});
		setTimeout(function(){ $scope.$apply(); });
	};
	
	$scope.repairAll = function( row ) {
		var repairRows = [];
		_.forEach( $scope.dataRecords, function( row ) {
			if( row.selected ) {
				repairRows.push( row );
			};
		});
		if( repairRows.length == 0 ){
			$scope.modalScope.alert( "Warning", "No rows selected.", "warning" )
			return null;
		} 
		$scope.modalScope.confirm( "", "Repair selected records?", "quest")
		.then( function( res ) {
			if( res ) {
				$scope.modalScope.loading( "Waiting..." );
				return Promise.map( repairRows, function( r ) {
					return $scope._repairRow( r )
					.then( function( res ){
						return res;
					} )
				})
				.then( function( data ) {
					$scope.getPageData();
					$scope.markAllRows = false;
					setTimeout(function(){ $scope.$apply(); });
				} )
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
	};
	
	$scope.getPageData = function() {
		 
		$scope.modalScope.loading( "Waiting..." );
		$scope.isError = false;
		return Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				'func'			:	"pawdpermtemplates.getDuplicatePermsPageData",
				'currentPage'	:	$scope.currentPage,
				'countRecordOnPage'	:	$scope.countRecordOnPage
			}
		}) )
		.then( function( res ){
			$scope.currentPage = res.currentPage;
			$scope.pageCount = res.pageCount;
			$scope.pageOfStr = $scope.currentPage + "/" + $scope.pageCount;
			$scope.dataRecords = res.DataArray;
			$scope.countRecords = res.countRecords;
			setTimeout(function(){ $scope.$apply(); });
		} )
		.caught( function( err ) {
			$scope.isError = true;
			$scope.modalScope.alert( "Error", err.message, "error") 
		} )
		.finally( function() {
			if( !$scope.isError ){
				$scope.modalScope.close();
			}
		})
	};
	
	$scope.getFilteredDocNameData = function() {
		$scope.currentPage = 1;
		$scope.getPageData();
	};
	
	$scope.prevPage = function(){
		if( $scope.currentPage > 1 ){
			$scope.currentPage = $scope.currentPage - 1;
			$scope.getPageData();
		}
	};
	
	$scope.nextPage = function(){
		if( $scope.currentPage < $scope.pageCount ){
			$scope.currentPage = $scope.currentPage + 1;
			$scope.getPageData();
		}
	};
	
	$scope.firstPage = function(){
		if( $scope.currentPage != 1 ){
			$scope.currentPage = 1;
			$scope.getPageData();
		}
	};
	
	$scope.lastPage = function(){
		if( $scope.currentPage != $scope.pageCount ){
			$scope.currentPage = $scope.pageCount;
			$scope.getPageData();
		}
	};
	
	$scope.refresh = function(){
		$scope.getPageData();
	};
	
	$scope._repairRow = function( row ) {
		$scope.modalScope.loading( "Waiting..." );
		$scope.isError = false;
		return Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: { 
				'func'			:	"pawdpermtemplates.RepairRow",
				'nodeID'		:	row.DataID,
				'permType'		:	row.ACLType,
				'rightID'		:	row.RightID,
				'permMask'		:	row.Permissions
			}
		}) )
		.then( function( res ){
			return true
		} )
		.caught( function( err ) {
			throw new Error(err.message)
		} )
	};
	
	$scope.updateCauntRecords = function() {
		$scope.currentPage = 1;
		$scope.getPageData();
	};	
	
	$scope.repairRow = function( row ) {
		$scope.modalScope.loading( "Waiting..." );
		$scope.isError = false;
		return $scope._repairRow( row )
		.then( function( res ){
			$scope.getPageData();
			setTimeout(function(){ $scope.$apply(); });
		} )
		.caught( function( err ) {
			$scope.isError = true;
			$scope.modalScope.alert( "Error", err.message, "error") 
		} )
		.finally( function() {
			if( !$scope.isError ){
				$scope.modalScope.close();
			}
		})
	};
	
	$scope.help = function() {
		$scope.modalScope.alert( "Help", "Sometimes the entries in the DTreeACL are duplicated, this leads to an error in reading permissions. This error can be seen on the object authority page. This interface allows you to find all such documents in the system and correct errors in them.", "message" );
	};
})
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
					 'height': ( newValue.h - 335 )
				 };
			};
		}, true);
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){ 
			scope.$apply();
		});
	}
})