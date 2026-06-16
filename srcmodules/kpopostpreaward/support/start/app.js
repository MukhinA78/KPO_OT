var app = angular.module('startApp', [ 'MavAngularDirectives', 'Directives' ] );

app.controller( 'mainCtrl', function( $scope, $timeout, $controller ) {
	
	var scopeBody = {
		exportToExel:function(){
			var filter = $( "#InvTablePanelID" ).jsGrid("getFilter");
			$scope.modalScope.loading( "Please, wait." );
			return Promise.resolve( $.ajax({
				type: "POST",
				url: g_vars.urlPrefix,
				data:{
					"func":"kpofin.getTrackerData",
					"allData":true,
					"filter":{"Name":filter.Name,"WFStatus":filter.WFStatus,"PostingYearID":filter.PostingYearID,"FI":filter.FI,"DepCodeID":filter.DepCodeID, "Initiator" : filter.Initiator, "pageIndex":0,"pageSize":0}
				}
			}) )
			.then( function( res ){
				$scope.modalScope.close();
				if( !res.ok ) {
					throw new Error( res.errMsg )
				}
				var repRecords =[];
				_.forEach( res.data, function( rec ) {
					repRecords.push( {
						Link : location.origin + '/otcs/cs.exe?func=ll&objaction=browse&objid=' + rec.DataID ,
						Name : rec.Name,
						"Documents Type": rec.Documents,
						Location : rec.Location,
						Initiator : rec.Initiator,
						Department : rec.DepCode,
						WFStatus : rec.WFStatus,
						PostingYear : rec.PostingYear,
						FI : rec.FI,
						StepName : rec.StepName
					} );
				} );
				var filename='XLSReports.xlsx';
				var ws = XLSX.utils.json_to_sheet(repRecords);
				var i = 0;
				for( i = 1; i<=repRecords.length; i++){
					ws['A'+(i+1)].l = { Target:ws['A'+(i+1)].v };
					ws['A'+(i+1)].v="open"
				}
				
				var wb = XLSX.utils.book_new();
				XLSX.utils.book_append_sheet(wb, ws, "People");
				XLSX.writeFile(wb,filename);
				//var sn = wb.SheetNames;
				//var ws = wb.Sheets[sn[0]]
				//var res  = XLSX.utils.sheet_to_json(ws);
				return null;
			} )
			.caught( function( err ) {
				$scope.modalScope.alert("Error", err.message, "error");
			} );
		},
		loadGridData : function( filter ) {
			return Promise.resolve( $.ajax({
				type: "POST",
				url: g_vars.urlPrefix,
				data:{
					"func":"ppawards.getStartData",
					"filter":filter
				}
			}) )
			.then( function( res ){
				if( !res.ok ){
					throw new Error( res.errMsg );
				}
				return Promise.resolve( { data : res.data, itemsCount : res.itemsCount } );
			} )
		},
		getDepartmentUsers : function() {
			return Promise.resolve( $.ajax({
				type: "POST",
				url: g_vars.urlPrefix,
				data:{
					"func":"ppawards.getDepartmentUsersAndFBType"
				}
			}) )
			.then( function( res ){
				if( !res.ok ){
					throw new Error( res.errMsg );
				}
				return Promise.resolve( { data : res.data, type : res.type } );
			} )
		},
		getUserManagersAndFBType : function() {
			return Promise.resolve( $.ajax({
				type: "POST",
				url: g_vars.urlPrefix,
				data:{
					"func":"ppawards.getUserManagersAndFBType"
				}
			}) )
			.then( function( res ){
				if( !res.ok ){
					throw new Error( res.errMsg );
				}
				return Promise.resolve( { data : res.data, type : res.type } );
			} )
		},
		getUserByLogin : function( login ) {
			return Promise.resolve( $.ajax({
				type: "POST",
				url: g_vars.urlPrefix,
				data:{
					"func":"ppawards.getUserByLogin",
					"login" : login
				}
			}) )
			.then( function( res ){
				if( !res.ok ){
					throw new Error( res.errMsg );
				}
				return Promise.resolve( res.data );
			} )
		},
		getFPALSVendorData : function( cn ) {
			return Promise.resolve( $.ajax({
				type: "POST",
				url: g_vars.urlPrefix,
				data:{
					"func":"ppawards.getFPALSVendorData",
					"contractNumber" : cn
				}
			}) )
			.then( function( res ){
				if( !res.ok ){
					throw new Error( res.errMsg );
				}
				return Promise.resolve( res.data );
			} )
		},
		createFeedBack : function( item ) {
			$scope.feedBackType = null;
			$scope.userManagers = null;
			$scope.userManagerID = null;
			$scope.fbNewName = item.AgreementType +"/" + item.ContractNumber + moment().format( "-DD/MM/YYYY" );
			$scope.item = item;
			$scope.modalScope.loading( "Please, wait." );
			return Promise.all( [ $scope.getFPALSVendorData( item.ContractNumber ), $scope.getUserManagersAndFBType(), $scope.getDepartmentUsers() ] )
			.spread( function( fpals, uRes, udRes ) {
				
				if( !( fpals && fpals != '' /*&& fpals.conOwner && fpals.conOwner.userID*/ ) ) {
					throw new Error( "Error get [Contract Owner] for Contract: " + $scope.item.ContractNumber );
				}
				if( !( uRes && uRes.data && uRes.data.type ) ) {
					throw new Error( "Error get Feedback Type." );
				}
				if( !( uRes.data.users && uRes.data.users.length > 0 ) ) {
					throw new Error( "Error get [Contract Owner] for Contract: " + $scope.item.ContractNumber );
				}
				if( !( udRes.data.users && udRes.data.users.length > 0 ) ) {
					throw new Error( "Error get [Department's users'] for Contract: " + $scope.item.ContractNumber );
				}
				
				$scope.feedBackType = uRes.data.type;
				$scope.userManagers = uRes.data.users;
				$scope.userManagerID = ( fpals.conOwner && fpals.conOwner.userID ) ? fpals.conOwner.userID : -1;
				$scope.departmentUsers = udRes.data.users;
				
				$scope.modalScope.close();
				return $scope.confirmScope.show( $scope.fbNewName, $scope.feedBackType, $scope.userManagers, $scope.departmentUsers, $scope.userManagerID )
				.then( function( res ) {
					if( res.ok ) {
						if( !res.uMID || !_.find( $scope.userManagers, { "id": res.uMID } ) ) {
							throw new Error( "User Manager not selected." );
						}
						if( res.DeputyUMID > 0  && ( !res.DeligateFrom || !res.DeligateTo ) ) {
							throw new Error( "Term of delegation isn't filled." );
						}
						$scope.modalScope.loading( "Please, wait." );
						return Promise.resolve( $.ajax({
							type: "POST",
							url: g_vars.urlPrefix,
							data:{
								"func":"ppawards.createFBNode",
								"nodeName": res.name,
								"uMID": ( res.uMID ) ? res.uMID : 0,
								"DeputyUMID": ( res.DeputyUMID ) ? res.DeputyUMID : 0,
								"DeligateFrom": ( res.DeligateFrom ) ? res.DeligateFrom : null,
								"DeligateTo": ( res.DeligateTo ) ? res.DeligateTo : null,
								"ContractWS_ID": item.DataID
							}
						}) )
						.then( function( res ){
							if( !res.ok ){
								throw new Error( res.errMsg );
							}
							window.open("/otcs/cs.exe?func=ll&objID=" + res.data + "&objAction=Scores", '_blank' );
							$scope.modalScope.close();
						} )
					}
				} )
			} )
			.caught( function( err ) {
				
				$scope.modalScope.alert("Error", err.message, "error")
			} );
		},
		start : function() {
			$( "#GridPanelID" ).jsGrid("loadData");
		},
		init : function(){
			
			$( "#GridPanelID" ).jsGrid( {
				width: "100%",
				height: "100%",
				filtering: true,
				editing: false,
				sorting: true,
				paging: true,
				pageLoading: true,
				autoload: false,
				pageSize: 30,
				pagerFormat: "current page: {pageIndex} &nbsp;&nbsp; {first} {prev} {pages} {next} {last} &nbsp;&nbsp; total pages: {pageCount} total items: {itemCount}",
				pagePrevText: "<",
				pageNextText: ">",
				pageFirstText: "<<",
				pageLastText: ">>",
				pageNavigatorNextText: "&#8230;",
				pageNavigatorPrevText: "&#8230;",
				fields: [ {
					name: "WorkspaceName",
					title: "Workspace Name",
					type: "text",
					width: '35%',
					itemTemplate: function( value, item ) {
						var $result = jsGrid.fields.control.prototype.itemTemplate.apply(this, arguments);
						var link= g_vars.urlPrefix + "?func=ll&objId=" + item.DataID + "&objAction=browse&viewType=1&nexturl=";
						var $customView = $("<a href='" + link + "'><img src='/img/kpopostpreaward/img/ws_large.png' style='width:16px;height:16px;'></a><a href='" + link + "' target='_blank' style='margin-left:5px;'>" + value + "</a>");
						return $result.add($customView);
					}
				}, {
					name: "DepartmentName",
					title: "Department Name",
					type: "text",
					filtering: true,
					align:'center',
					width: 'auto',
					itemTemplate: function( value, item ) {
						var $result = jsGrid.fields.control.prototype.itemTemplate.apply(this, arguments);
						var $customView
						if ( value ) {
							$customView = $("<span>" + value + "</span>");
						}
						return $result.add($customView);
					}
				}, {
					name: "ContractNumber",
					title: "Contract Number",
					type: "text",
					filtering: true,
					width: 'auto',
					align:'center',
					itemTemplate: function( value, item ) {
						var $result = jsGrid.fields.control.prototype.itemTemplate.apply(this, arguments);
						var $customView = $("<span style='font-weight: bold;'>" + value + "</span>");
						return $result.add($customView);
					}
				}, {
					name: "AgreementType",
					title: "Agreement Type",
					type: "text",
					filtering: true,
					width: 'auto',
					align:'center',
					itemTemplate: function( value, item ) {
						var $result = jsGrid.fields.control.prototype.itemTemplate.apply(this, arguments);
						var $customView = $("<span style='font-weight: bold;'>" + value + "</span>");
						return $result.add($customView);
					}
				}, {
					name: "ContractType",
					title: "Contract Type",
					type: "text",
					filtering: true,
					width: 'auto',
					align:'center',
					itemTemplate: function( value, item ) {
						var $result = jsGrid.fields.control.prototype.itemTemplate.apply(this, arguments);
						var $customView = $("<span style='font-weight: bold;'>" + value + "</span>");
						return $result.add($customView);
					}
				}, {
					name: "VendorName",
					title: "Vendor Name",
					type: "text",
					filtering: true,
					width: 'auto',
					align:'center',
					itemTemplate: function( value, item ) {
						var $result = jsGrid.fields.control.prototype.itemTemplate.apply(this, arguments);
						var $customView = $("<span style='font-weight: bold;'>" + value + "</span>");
						return $result.add($customView);
					}
				}, {
					name: "VendorCode",
					title: "Vendor Code",
					type: "text",
					filtering: true,
					width: 'auto',
					align:'center',
					itemTemplate: function( value, item ) {
						var $result = jsGrid.fields.control.prototype.itemTemplate.apply(this, arguments);
						var $customView = $("<span style='font-weight: bold;'>" + value + "</span>");
						return $result.add($customView);
					}
				}, {
					type: "control_custom", width: 50, align:'center',
					itemTemplate: function( value, item ) {
						var $result = jsGrid.fields.control.prototype.itemTemplate.apply( this, arguments );
						var $customButton
						
						$customButton = $("<img src='/img/kpopostpreaward/img/Rocket.png' alt='Create' class='rocketButton' title='Create Feedback' width='16' height='16' border='0'>")
						.click( function( e ) {
							$scope.createFeedBack( item );
							e.stopPropagation();
						} );
						
						return $result.add($customButton);
					}
				} ],
				controller: {
					loadData: $scope.loadGridData
				}
			} );
		}
	};
	
	$scope.initInterval = window.setInterval( function() {
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$scope.init();
		}
	}, 10 );
} );
