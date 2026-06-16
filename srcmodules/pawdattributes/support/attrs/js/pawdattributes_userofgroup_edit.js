var selectGroupCtrl = function ($scope, $http, $q) {
	angular.element( document ).ready( function () {
		$scope.selectedgroup = ( commonData.selectGroup )?commonData.selectGroup:null;
		$scope.selectedgroupname = ( commonData.selectGroupName )?commonData.selectGroupName:"";
		$scope.eventInterval = null;
		$scope.wPopUpWindow = null;
		
		$scope.selectGroup = function() {
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			var fName = ""
			if( document.CreateAttrForm ) {
				fName = "CreateAttrForm";
			} else {
				fName = "EditAttrForm";
			}
			$scope.wPopUpWindow = window.open( urlPrefix + "?func=user.SelectUserDlg&title=" + commonData.selectUserXLATEMsg + 
				"&NoUsers=true" + 
				
				"&formname=" + fName + 
				"&fieldprefix=SelectGroup", 
				'', 
				'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !$scope.eventInterval ) {
				$scope.eventInterval = window.setInterval( function() {
					try {
						if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow .closed ) {
							window.clearInterval( $scope.eventInterval );
							
							$scope.selectedgroup = $("#SelectGroup_ID").val();
							$scope.selectedgroupname = $("#SelectGroup_Name").val();
							setTimeout(function(){ $scope.$apply(); });
							//
							$scope.eventInterval = null;
							$scope.wPopUpWindow = null;
						}
					} catch( e ) {
						if( console ) {
							console.log( "Error: ", e );
						}
						window.clearInterval( $scope.eventInterval );
						$scope.eventInterval = null;
						$scope.wPopUpWindow = null;
					}
				}, 300 )
			}
		};
	} )
};