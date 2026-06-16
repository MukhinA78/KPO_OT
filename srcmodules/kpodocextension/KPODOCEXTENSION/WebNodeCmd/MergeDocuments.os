package KPODOCEXTENSION::WebNodeCmd

public object MergeDocuments inherits KPODOCEXTENSION::WebNodeCmd::WebNodeCmd
	override boolean fEnabled = true
	override string fName = "EDPM Merge with Master"
	override string fQueryString = "func=kpodocex.MergeDocuments&masterID=%1&coverID=%2&errMsg=%3"
	override boolean fIsPromoteable = false
	override integer fMenuSectionID = 8
	override boolean fOpenInNewTab = false
	override	boolean  fIncludeNextUrl = true
	
	string fPackageType
	
	override function list _Nodetypes()
		return {144}
	end
	
	override function boolean _SubclassIsEnabled(object prgCtx, dynamic node, dynamic parent = Undefined)
		if( !isDefined( parent ) )
			return false
		end
		if( parent.SubType != 136 )
			return false
		end
		assoc res = KPODOCEXTENSION::Utils::SysUtils.isControlledDocument( prgCtx, node.DataID )
		if !res.ok || !res.value
			return false
		end
		if( node.Ordering == 0 )
			return true
		end
		string name = node.Name
		integer len = Length( name )
		if( len <= 16 )
			return false
		end
		string check = name[ len-15 : len ]
		if( check == 'Cover Sheet.xlsx' )
			return true
		end
		return false
	end
	
	override function String _QueryString(\
		Record		args, \
		Dynamic		node )
		
		object 		prgCtx = args.prgCtx
		String		queryString, sqlStr, errMsg
		assoc		res
		integer masterID, coverID
		
		if( node.Ordering == 0 )
			masterID = node.DataID
			sqlStr = "select DataID from DTree where ParentID = %1 and Name like ('%%%2')"
			sqlStr = str.format( sqlStr, node.ParentID, 'Cover Sheet.xlsx' )
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
			if(res.ok && Length( res.data ) > 0 )
				coverID = res.data[1].DataID
			else
				errMsg = "Cover Sheet wasn't finded."
			end
		else
			coverID = node.DataID
			sqlStr = "select DataID from DTree where ParentID = %1 and Ordering = %2"
			sqlStr = str.format( sqlStr, node.ParentID, 0 )
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
			if(res.ok && Length( res.data ) > 0 )
				masterID = res.data[1].DataID
			else
				errMsg = "Master document wasn't finded."
			end
		end
		
		queryString = Str.Format( .fQueryString, masterID, coverID, errMsg )
		
		return queryString
	end
end
