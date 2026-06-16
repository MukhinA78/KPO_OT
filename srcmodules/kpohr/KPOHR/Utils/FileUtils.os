package KPOHR::Utils

public object FileUtils inherits KPOHR::KpohrRoot

	script createNewNode
		function Assoc createNewNode (
			DAPISESSION dSession, 
			DAPINODE parentNode, 
			Integer nodeType, 
			String fileName, 
			String localFilePath, 
			String extMIMEType,
			dynamic attrsMapSettings = undefined)
			
			extMIMEType = getMimeTypeByFileName(str.lower(extMIMEType))
			
			Assoc retValue = Assoc.CreateAssoc()
			DAPINODE newNode
			
			Object llnode = $LLIApi.LLNodeSubsystem.GetItem(nodeType)
			if isDefined(llnode) and isNotError (llnode)
				newNode = DAPI.AllocNode(dSession)
			else
				retValue.ok 	= false
				retValue.errMsg = "Function createNewNode caused error while fetching llnode for type: '"+Str.String(nodeType) + "'"
				return retValue
			end
			
			if  isUnDefined(newNode) or isError (newNode)
				
				retValue.ok = false
				retValue.errMsg = "Function createNewNode caused error while allocating new DAPINODE."
				return retValue
			end
			
			newNode.pSubType = nodeType
			newNode.pName = fileName
			
			Assoc createInfo = Assoc{"InheritNode": parentNode}
			
			// Get AttrData of original
			assoc res = $DOCTEMPLATES.Util.GetCategoriesForNode($sscommon.Utils.getAdminPrgCtx(), parentNode, TRUE)
			dynamic AttrData
			if(res.OK)
				AttrData = res.AttrData
				//attrsMapSettings
				integer i
				list cats = assoc.keys(AttrData.fData)
				for(i = 1; i <= length(cats); i+=1)
					dynamic cat = cats[ i ]
					if(cat[i] != attrsMapSettings.data.DocumentTypeCategoryID)
						continue
					end
					if(isFeature(AttrData.fData.(cat).Values[ 1 ], attrsMapSettings.data.DocumentTypeAttributeID)) 
						AttrData.fData.(cat).Values[ 1 ].(attrsMapSettings.data.DocumentTypeAttributeID).Values = {attrsMapSettings.data.CVRecordID}
					end
				end
				createInfo.AttrDataObj = AttrData
			end
			
			Assoc exeRes = llnode.NodeCreate(newNode, parentNode, createInfo, FALSE, undefined)
			
			if !exeRes.ok
				retValue.ok 	= false
				retValue.errMsg = exeRes.errMsg
				return retValue	
			elseif(res.OK)
				res = llnode.NodeCategoriesUpdate (newNode, attrData)
				if !res.ok
					return res
				end
			end 
			
			retValue = addVersion (dSession, newNode, fileName, localFilePath, extMIMEType)
			return retValue
		end
		
		function Assoc addVersion (DAPISESSION dSession, DAPINODE node, String fileName, String localFilePath, String extMIMEType)
			Assoc 		retValue = Assoc.CreateAssoc()
			DAPIVERSION nodeAttachment 	= DAPI.AllocVersion(dSession)
			
			if  isUnDefined(nodeAttachment) or isError (nodeAttachment)
				retValue.ok 	= false
				retValue.errMsg = "Function createNewNode caused error while allocating new DAPIVERSION."
				return retValue
			end
				
			nodeAttachment.pMIMEType	= extMIMEType
			nodeAttachment.pFileName 	= fileName
			
			Integer exeRes = DAPI.AddVersion(node, nodeAttachment, '', localFilePath)
			
			if exeRes == DAPI.OK
				retValue.ok = true
				Integer verNum = nodeAttachment.pNumber
				Record result = RecArray.CreateRecord({"objectId","versionNum", "fileName"},{node.pID,verNum,fileName})
				retValue.result	= result
			else
				retValue.ok 	= false
				retValue.errMsg = "Function addVersion caused error while adding version for node: '"+Str.String(node.pID)+"' ."
			end	
			return retValue	
		end
		
		function string getMimeTypeByFileName(string fileExt)
			string mimeType = 'application/octet-stream'
			switch fileExt
				case 'pdf'
					mimeType = 'application/pdf'
				end
				case 'jpg'
					mimeType = 'image/jpg'
				end
				case 'jpeg'
					mimeType = 'image/jpeg'
				end
				case 'png'
					mimeType = 'image/png'
				end
				case 'tip'
					mimeType = 'image/tip'
				end
				case 'tif', 'tiff'
					mimeType = 'image/tiff'
				end
				case 'bmp'
					mimeType = 'image/bmp'
				end
				case 'xls'
					mimeType = 'application/vnd.ms-excel'
				end
				case 'xlsx'
					mimeType = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
				end
				case 'xhtml'
					mimeType = 'application/xhtml+xml'
				end
				case 'docx'
					mimeType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
				end
				case 'dotx'
					mimeType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.template'
				end
				case 'doc', 'dot'
					mimeType = 'application/msword'
				end
				case 'pptx'
					mimeType = 'application/vnd.openxmlformats-officedocument.presentationml.presentation'
				end
				case 'ppt'
					mimeType = 'application/vnd.ms-powerpoint'
				end
				case 'msg'
					mimeType = 'application/vnd.ms-outlook'
				end
				case 'zip'
					mimeType = 'application/zip'
				end
				case 'rar'
					mimeType = 'application/vnd.rar'
				end
				default
					mimeType = 'application/octet-stream'
				end
			end
			return mimeType
		end
	endscript
end
