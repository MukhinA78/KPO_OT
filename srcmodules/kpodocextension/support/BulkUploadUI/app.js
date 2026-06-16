//var app = angular.module('App', ['MavAngularDirectives','Directives'/*, 'Schedulers', 'Logs'*/]);
app.controller('mainCtrl', function($scope, $sce, $timeout, Model ) {
	$scope.gv = gv;	
	$scope.model = new Model();
	
	$scope.data = $scope.model.getTemplatesHeader();
	$scope.templateData = {};
	$scope.templateSelected = false;
	$scope.addNewBUTemplate = function() {
		$scope.modalScope.loading( "Please, wait.");
		$scope.model.selectOtObject( 'SelectObjectInput', 0, 'Select XLSX describing upload structure', $scope )
		.then( function( res ) {
			if( res.ok  ) {
				
				$.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"	:	"kpodocex.AddNewWP",
						"objID"	:	res.objID,
					}
				} ).done( function( data ) {
						if( data.ok  ) {
							$scope.$apply();
							window.location.reload();
						} else {
							$scope.modalScope.alert( "Error", data.errMsg, "error");
						}
					} )
			} else {
				throw new Error( res.errMsg )
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function() {
			setTimeout( function() { $scope.$apply(); } );
		} )
	};
	
	$scope.delSelectedTemplate = function(data){
		$scope.modalScope.confirm("", "Delete row?", "quest")
		.then( function( res ) {
			if( res ) {
				if( !$scope.selectedTemplateRow ){
					throw new Error( "Row wasn't selected" );
				}
				return $scope.model.delSelectedTemplate( $scope.selectedTemplateRow['id'] )
				.then( function( res ) {
					if( res.ok ) {
						//_.remove( $scope.data.headersData, { "$$hashKey": $scope.selectedTemplateRow['$$hashKey'] } );
						$scope.modalScope.alert("Success", res.Msg, "Successfully" )
						.then( function(res){
							if (!res.ok){
								window.location.reload()
							}});
					} else {
						throw new Error( res.errMsg );
					}
				} )
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function() {
			setTimeout( function() { $scope.$apply(); } );
		} )
	};
	
	$scope.selectTemplate = function( data, hard ) {
		if( data && (!$scope.selectedTemplateRow || ( $scope.selectedTemplateRow.id != data.id ) || hard ) ) {
			$scope.selectedTemplateRow = data;
			$scope.templateSelected = true;
		} else {
			return true
		}
		//return $scope.model.getTemplateData( $scope.selectedTemplateRow.fullname )
		return $scope.model.getTemplateData( $scope.selectedTemplateRow )
		.then( function( res ) {
			//$scope.model.saveEnabled = true;
			$scope.model.rightpanelEnabled = true;
			$scope.model.saveEnabled = !(res.data.hasOwnProperty("CheckValue")&&(res.data.CheckValue==="Unpackaged"));
			$scope.model.addButtonsEnabled = (res.data.hasOwnProperty("CheckValue")&&(res.data.CheckValue==="Unpackaged"));
			console.log( ">>>>>>>> RES: ", res )
			$scope.templateData.headersColumns = res.data.columns;
			$scope.templateData.gridData = res.data.gridData;
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function() {
			setTimeout( function() { $scope.$apply(); } );
		} )
	};
	
	$scope.selectTemplateRecord = function( data ) {
		var objectSel = event.target ;
		var host = document.location.host;
		var runRH = true;
		if (data.hasOwnProperty("CheckValue")&&(data.CheckValue==="Unpackaged")) {runRH = false;}
		if ((objectSel.type != "select-one")&&(runRH)){	
			return $scope.model.addCategory( data )
			.then( function( res ) {
				console.log( ">>>>>>>> RES: !!!!!!!!!!!!!!!!",  res)
				var link = "http://"+host+"/otcs/cs.exe?func=ll&_caller=ngdmenu&objId="+res.idInOT+"&objAction=attrvaluesedit&version=0" + "&nexturl=%2Fotcs%2Fcs.exe%3Ffunc%3Dcsui.closewindow";
				window.open(link,"test", "width=850,height=800");
			} )
			.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
			} )
				

		}	 
	};
	
	$scope.saveCurrentSettings = function() {
		$scope.modalScope.loading( "Please, wait.");
		let count = 0
		angular.forEach($scope.templateData.gridData, function(val, index){
			console.log(val)
			if (!(val.DocNumKPO) || val.DocNumKPO == ''){
				count = count + 1
			}
		})
		if (count > 0){
			$scope.modalScope.alert( "Error", "Please refresh page or fill all attributes in documents", "error");
		}else{
		 	return $scope.model.upload( $scope.templateData )
			.then( function( res ) {
				window.location.reload();
			} )
			.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
			} )
		}
	};
	
	$scope.fillDDMNumbers = function() {
		//$scope.modalScope.alert( "Error", "Function fillDDMNumbers still empty", "error");
		var transid = this.selectedTemplateRow.transid;
		
		$.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"		:	"kpodocex.FindDDM",
						"transid"	:	transid
					}
				} ).done( function( data ) {
						if( data.ok  ) {
							var link = "/otcs/cs.exe?func=ll&objid=";
							link += data.id;
							link += "&objAction=FillDDMWithKPONumbers&hideheader=true";
							
							window.open(link,"FillDDM", "width=850,height=800");
						} else {
							$scope.modalScope.alert( "Error", data.errMsg, "error");
						}
					} )
	};
	$scope.checkDDMRecip = function() {
		//$scope.modalScope.alert( "Error", "Function checkDDMRecip still empty", "error");
		var transid = this.selectedTemplateRow.transid;
		
		$.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"		:	"kpodocex.FindDDM",
						"transid"	:	transid
					}
				} ).done( function( data ) {
						if( data.ok  ) {
							var link = "/otcs/cs.exe?func=ll&objid=";
							link += data.id;
							link += "&objAction=CheckDDMRecipients&hideheader=true";
							
							window.open(link,"FillDDM", "width=850,height=800");
						} else {
							$scope.modalScope.alert( "Error", data.errMsg, "error");
						}
					} )
		
	};
	$scope.openDDM = function() {
		//$scope.modalScope.alert( "Error", "Function openDDM still empty", "error");
		var transid = this.selectedTemplateRow.transid;
		
		$.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"		:	"kpodocex.FindDDM",
						"transid"	:	transid
					}
				} ).done( function( data ) {
						if( data.ok  ) {
							var link = "/otcs/cs.exe?func=Edit.Edit&nodeid=";
							link += data.id;
							link += "&uiType=2&ReadOnly=True&nexturl=%2Fotcs%2Fcs.exe%3Ffunc%3Dcsui.closewindow";
							
							window
							.open(link, '_blank')
							.focus();
						} else {
							$scope.modalScope.alert( "Error", data.errMsg, "error");
						}
					} )
	};
	$scope.openVDR = function() {
		//$scope.modalScope.alert( "Error", "Function openVDR still empty", "error");
		
		var link = '/otcs/cs.exe/open/' + this.selectedTemplateRow.transid;
		
		window.open(link, '_blank');
	};
	
	$scope.refresh = function() {
		window.location.reload();
	};
	
	$scope.trustSrc = function( src ) {
		return $sce.trustAsResourceUrl(src);
	};
	
	$scope.init = function() {
		
		//$scope.modalScope.loading($scope.gv.translates.waiting);
		$("#panel-left").resizable( {
			handles: "e",
			handleSelector: "#splitter-left",
			resizeHeight: false
		} );
		return $scope.model.getAllHeaderTemplates()
		.then( function( templatesData ) {
			
			var data = templatesData.data
			_.forEach( data, function( item ) {
				$scope.data['headersData'].push( {	
					"id"				:	item.id,
					"name"				:	item.Name,
					"fullname"			:	item.Name,
					"transid"			:	item.transid,
					"XLSDataID"			:	item.XLSDataID,
					"loaded"			: 	item.loaded
				} )
			} )
		} )
		.finally( function() {
			
			setTimeout( function() { $scope.$apply(); } );
		} )
	};
	$timeout(function() {
		$scope.$watch('modalScope', function() {
			if( $scope.modalScope ) {
				$scope.init();
			}
		} )
	});
});