package KPODICTIONARIES::Utils

public object ChangeSchemaUtils inherits KPODICTIONARIES::Root
	
	function boolean isOldSchemaValue(
				Object prgCtx, \
				dynamic value)
		
		if IsUndefined(value)
			return false
			// but really this situation is pretty bad! We have not call this function with Undefined value
		end
		
		string sqlStr3 = "select top 1 * from [KPO_MDicts_Values] where [Value] = %1"
		sqlStr3 = str.format(sqlStr3, value)
		assoc res3 = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr3)
		if (res3.ok && Length(res3.data) > 0)
			
			return false
		else
			
			return true 
		end
	end
	
	function Assoc GetDataForUpdate(Object prgCtx, 
									 integer parentID = undefined, 
									 integer subType = undefined, 
									 string Query = undefined,
									 integer groupCount = undefined)
		
		List		groupIds
		
		Assoc		ret	= Assoc{"ok":true}
		// create history table
		String sqlStr = "IF OBJECT_ID ('UpdateMDictSchema_History_001', N'U') IS NULL  begin create table [UpdateMDictSchema_History_001] ([DataID] [int] NULL, [OldValue] [bigint], [Status] [bit], [ErrMsg] [nvarchar] (max)) end"
		Assoc  res = $SSCommon.Utils.execSQL(prgCtx, this, sqlStr, true)
		
		//if ( !isDefined(subType) || isError(subType) || subType < 0)
		//	subType = 144
		//end 
		
		//string excludeSql = "	and t.DataID not in (select DataID from [UpdateCategoriesForParent_History_001]) "
		string excludeSql = " select distinct t.DataID from uData t " +
							" left join UpdateMDictSchema_History_001 as h on  h.DataID = t.DataID " +
							" where h.DataID is null"
		
		if (isDefined(parentID) && isNotError(parentID))
			
			sqlStr = Str.Format(	"with uData(DataID) as (" +
									"select abs(DataID) from (" +
									"	select distinct dt.DataID  from DTreeAncestors t " +
									"	left join DTreeCore dt on dt.DataID = t.DataID " +
									"		where (t.AncestorID = %1 or  t.AncestorID = -%1) " +
									"			and (t.DataID <> AncestorID and t.DataID + AncestorID <> 0) " +
									(( isDefined(subType) && subType >= 0) ? "and dt.SubType = %2 " : "") +
									
									") r)", parentID, SubType)
			sqlStr = sqlStr + excludeSql
		end
		 
		if ( isDefined(Query) && isNotError(Query) && Query != '')
			
			string sqlMainPart = Str.FromBase64(Query)
			sqlStr = "with uData(DataID) as (" + sqlMainPart + ") " + excludeSql
		end
		
		res = $SSCommon.Utils.execSQL(prgCtx, this, sqlStr)
		
		if (!isDefined(groupCount))
			
			groupCount = 20
		end
		
		ret.count = 0
		Integer	len = 0
		if (res.ok)
			integer i = 1, j = 1
			list	iterArr 
			len = Length(res.data)
			len = (len>0)?len:0
			for (i = 1; i<=len; i+=1)
				if (j < groupCount && i < Length(res.data))
					
					iterArr = List.SetAdd(iterArr, res.data[i].DataID)
				else
					
					iterArr = List.SetAdd(iterArr, res.data[i].DataID)
					groupIds = List.setAdd(groupIds, iterArr)
					j = 0
					iterArr = {}
				end
				j+=1
			end
			ret.count = len
			ret.dataForUpdate = groupIds
			return ret
		else
			return res
		end
	end
end
