package PAWDATTRIBUTES

public object PAWDAttributesRoot

	public		Object	Globals = PAWDATTRIBUTES::PAWDAttributesGlobals
	
	public function Void Startup()
		//
		// Initialize globals object
		//
		
		Object	globals = $PAWDAttributes = .Globals.Initialize()
		$PAWDATTRIBUTES.Logger = $sscommon.LoggerSubsystem.getLogger('pawdattributes')
		
		// apply patches
		
		//PAWDATTRIBUTES::PatchedObjects::AttrData.New()
		//PAWDATTRIBUTES::PatchedObjects::ColumnUtil.New()
		//PAWDATTRIBUTES::PatchedObjects::NodeUtils.New()
		//PAWDATTRIBUTES::PatchedObjects::WebNode.New()
		//PAWDATTRIBUTES::PatchedObjects::WebOTCIndexUtils.New()
		PAWDATTRIBUTES::OverrideObjects::AdvancedVersionType.New()
		
		//
		// Initialize objects with __Init methods
		//
		
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
		
		// 600 $PME_DocsDictionaryAttr
		// 620 $PME_DocsDictionaryMAttr
		$AttrTypeUser = 14
		$PAWDATTRIBUTES_Real_Attr = 10890
		$PAWDATTRIBUTES_Integer_Attr = 640
		$PAWDATTRIBUTES_String_Attr = 650
		$PAWDATTRIBUTES_StringMultilineAttrAttr = 651
		$PAWDATTRIBUTES_Boolean_Attr = 670
		$PAWDATTRIBUTES_Date_Attr = 630
		$PAWDATTRIBUTES_User_Attr = 615
		$PAWDATTRIBUTES_UserOfGroup_Attr = 614
		$PAWDATTRIBUTES_String_PopUp_Attr = 616
		$PAWDATTRIBUTES_StringClassificationPath = 652
		$PAWDATTRIBUTES_String_Radio_Attr = 653
		$PAWDATTRIBUTES_String_System_Name_Attr = 691
		$PAWDATTRIBUTES_String_Document_Number_Attr = 690
		$PAWDATTRIBUTES_DocumentLink_Integer_Attr = 641
		$PAWDATTRIBUTES_Security_Template_Attr = 642
		$PAWDATTRIBUTES_String_PopUp_Select_Attr = 631
		$PAWDATTRIBUTES_String_PopUp_Select_Key_Attr = 632
		$PAWDATTRIBUTES_String_NickName = 610
		$PAWDATTRIBUTES_String_SAP_Request_Attr = 660
		$PAWDATTRIBUTES_String_SAP_Manual_Select_Attr = 680
		
		$PAWDATTRIBUTES_Set_Attr = 605
		
		$PAWDATTRIBUTES_XRef_Attr = 710 //column
		
		$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( 0, { $PAWDATTRIBUTES_Set_Attr,
																	$PAWDATTRIBUTES_UserOfGroup_Attr,
																	$PAWDATTRIBUTES_User_Attr,
																	$PAWDATTRIBUTES_String_PopUp_Attr,
																	$PAWDATTRIBUTES_Date_Attr,
																	$PAWDATTRIBUTES_String_PopUp_Select_Attr,
																	$PAWDATTRIBUTES_String_PopUp_Select_Key_Attr,
																	$PAWDATTRIBUTES_Integer_Attr,
																	$PAWDATTRIBUTES_DocumentLink_Integer_Attr,
																	$PAWDATTRIBUTES_Security_Template_Attr,
																	$PAWDATTRIBUTES_String_Attr,
																	$PAWDATTRIBUTES_StringMultilineAttrAttr,
																	$PAWDATTRIBUTES_StringClassificationPath,
																	$PAWDATTRIBUTES_String_SAP_Request_Attr,
																	$PAWDATTRIBUTES_Boolean_Attr,
																	$PAWDATTRIBUTES_String_SAP_Manual_Select_Attr,
																	$PAWDATTRIBUTES_String_Document_Number_Attr,
																	$PAWDATTRIBUTES_String_System_Name_Attr,
																	$PAWDATTRIBUTES_XRef_Attr,
																	$PAWDATTRIBUTES_Real_Attr,
																	$PAWDATTRIBUTES_String_NickName,
																	$PAWDATTRIBUTES_String_Radio_Attr } )
																	
		$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( 2, {	$PAWDATTRIBUTES_Set_Attr,
																	$PAWDATTRIBUTES_UserOfGroup_Attr,
																	$PAWDATTRIBUTES_User_Attr,
																	$PAWDATTRIBUTES_String_PopUp_Attr,
																	$PAWDATTRIBUTES_Date_Attr,
																	$PAWDATTRIBUTES_String_PopUp_Select_Attr,
																	$PAWDATTRIBUTES_String_PopUp_Select_Key_Attr,
																	$PAWDATTRIBUTES_Integer_Attr,
																	$PAWDATTRIBUTES_DocumentLink_Integer_Attr,
																	$PAWDATTRIBUTES_Security_Template_Attr,
																	$PAWDATTRIBUTES_String_Attr,
																	$PAWDATTRIBUTES_StringMultilineAttrAttr,
																	$PAWDATTRIBUTES_StringClassificationPath,
																	$PAWDATTRIBUTES_String_SAP_Request_Attr,
																	$PAWDATTRIBUTES_Boolean_Attr,
																	$PAWDATTRIBUTES_String_SAP_Manual_Select_Attr,
																	$PAWDATTRIBUTES_String_Document_Number_Attr,
																	$PAWDATTRIBUTES_String_System_Name_Attr,
																	$PAWDATTRIBUTES_XRef_Attr,
																	$PAWDATTRIBUTES_Real_Attr,
																	$PAWDATTRIBUTES_String_NickName,
																	$PAWDATTRIBUTES_String_Radio_Attr } )
																	
		$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( 3, {	$PAWDATTRIBUTES_Set_Attr,
																	$PAWDATTRIBUTES_UserOfGroup_Attr,
																	$PAWDATTRIBUTES_User_Attr,
																	$PAWDATTRIBUTES_String_PopUp_Attr,
																	$PAWDATTRIBUTES_Date_Attr,
																	$PAWDATTRIBUTES_String_PopUp_Select_Attr,
																	$PAWDATTRIBUTES_String_PopUp_Select_Key_Attr,
																	$PAWDATTRIBUTES_Integer_Attr,
																	$PAWDATTRIBUTES_DocumentLink_Integer_Attr,
																	$PAWDATTRIBUTES_Security_Template_Attr,
																	$PAWDATTRIBUTES_String_Attr,
																	$PAWDATTRIBUTES_StringMultilineAttrAttr,
																	$PAWDATTRIBUTES_StringClassificationPath,
																	$PAWDATTRIBUTES_String_SAP_Request_Attr,
																	$PAWDATTRIBUTES_Boolean_Attr,
																	$PAWDATTRIBUTES_String_SAP_Manual_Select_Attr,
																	$PAWDATTRIBUTES_String_Document_Number_Attr,
																	$PAWDATTRIBUTES_String_System_Name_Attr,
																	$PAWDATTRIBUTES_XRef_Attr,
																	$PAWDATTRIBUTES_Real_Attr,
																	$PAWDATTRIBUTES_String_NickName,
																	$PAWDATTRIBUTES_String_Radio_Attr } )
	end
	
	public function err( string msg )
		return Assoc{ "ok":false, "errMsg": msg }
	end
	
	public function ok()
		return Assoc{ "ok":true, "errMsg": "" }
	end
end
