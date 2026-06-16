package KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL

public object #'DocumentType-CompoundDocument'# inherits TRANSMITTAL::DocumentType::CompoundDocument

	override Script PrepareToZip

		function Assoc PrepareToZip (	Object prgCtx, \
									DAPINode transmittal,\
									DAPINode generation, \
									DAPINode original, \
									String outputPath, \
									Boolean useTransRenditions = FALSE, \
									String RenderExt="pdf" , \																		
									DAPINode originalcpy = undefined)
	
			RecArray	attachments	= RecArray.Create( { "FilePath", "MimeType", "DisplayName", "Encoding", "ZipDirectory", "filesize", "OK" } )
			Assoc result
			result.OK = true
		
			Assoc copyData
			String where
		
			DAPINode release	= undefined
			Dynamic status		= undefined
			
			Integer fileSize	= 0
			
			String pathName		= ""
			String dirName		= ""
			String verType		= ""
			String fileName		= ""
		
			List children		= {}
			List rendChildren	= {}
			DAPINode child		= undefined
			DAPINode eachChild  = undefined
			Record		transListData
			List nodesList = {}
			DAPINode transList
			Object dapiCtx
			
			Object llnode = $LLIAPI.LLNodeSubsystem.GetItem( transmittal.pSubType )
		
		
			if isDefined(generation.pExAtt1)
				verType = generation.pExAtt1
			end
		
			if  IsDefined(originalcpy)
				result = $Transmittal.Utils.ReleaseGet(originalcpy, generation.pMajor, generation.pMinor)
			else
				result = $Transmittal.Utils.ReleaseGet(original, generation.pMajor, generation.pMinor)
			end
			
			if result.OK
				release = result.release
			else
				return result
			end
			
			// Get transmtital list data
			if ( result.OK )
				status = llnode.GetTransmittalList( transmittal )
				
				if ( status.OK )
					transList = status.TransmittalList
				else
					result.OK = FALSE
					result.errMsg = status.errMsg
				end
			end
			
			if ( result.OK )
				status = $LLIAPI.NodeUtil.FindDapiCtx( release )
				if ( status.OK )
					dapiCtx = status.DapiCtx
				else
					result.OK = FALSE
				end
			end
			
			if (result.OK)
				status = $LLIAPI.LLNodeSubsystem.GetItem($TypeTransmittalList).GetMetadata(transList)
				if ( status.OK )
					transListData = status.Metadata
				else
					result.OK = FALSE
					result.errMsg = status.errMsg
				end
			end
			
			// get document container node in the release
			where = Str.Format( 'SubType=%1', $TypeCompoundDoc )
			children = DAPI.ListSubNodes(release, where )
			// The container has all the docs for the release
			children = DAPI.ListSubNodes(children[1])
			
			if ( IsFeature(transListData,'mergedoc') && IsDefined(transListData.mergedoc) && transListData.mergedoc )
	
				nodesList = List.SetAdd( nodesList, release )
			
			elseif ( (IsFeature(transListData,'mergedoc') && ( !transListData.mergedoc ) && ( IsDefined( transListData.RenditionType ) ) && ( transListData.RenditionType != "" ) && verType != "" ) || verType != "" )
	
				//Get Vertype rendition from the release node.
				result = $Transmittal.Utils.GetCompDocTransmittalRendition( prgCtx, release.pID, verType )
				if ( result.ok )
	
					child = DAPI.GetNodeByID( dapiCtx.fSession, result.selectedRenditionDataID )
	
					if ( IsError( child ) )
	
						result.OK = false
						result.errMsg = [TRANSMITTAL_ERRMSG.UnableToRetrieveRendition]
	
					else
	
						nodesList = List.SetAdd( nodesList, child )
	
					end
					
				end
				
			elseif ( transListData.sendallrenditions && verType == "")	// For Send All Renditions
	
				rendChildren = DAPI.ListSubNodes( release, Str.Format( 'SubType=%1', $TypeFolder ) )
				
				// To send all renditions of the selected release
				if ( Length( rendChildren ) > 0 && transListData.sendall_deliverytype)
	
					nodesList = DAPI.ListSubNodes( rendChildren[ 1 ] )
	
					// To send parent compound document of the release(i.e,Child documents)
					if( transListData.sendall_send_parent && Length( children ) > 0 )
	
						for eachChild in children
	
							nodesList = List.SetAdd( nodesList, eachChild )
	
						end
	
					end
	
				elseif ( Length( rendChildren ) > 0 && !transListData.sendall_deliverytype && IsDefined( transListData.sendall_renditiontype ) && Length( transListData.sendall_renditiontype ) > 0 )
					//To send selected Rendition type from the release node.
					result = $Transmittal.Utils.GetCompDocTransmittalRendition( prgCtx, release.pID, transListData.sendall_renditiontype )
					if ( result.ok )
		
						child = DAPI.GetNodeByID( dapiCtx.fSession, result.selectedRenditionDataID )
						
						if ( IsError( child ) )
		
							result.OK = false
							result.errMsg = [TRANSMITTAL_ERRMSG.UnableToRetrieveRendition]
		
						else
		
							nodesList = List.SetAdd( nodesList, child )
							
							// To send parent compound document of the release(i.e,Child documents)
							if( transListData.sendall_send_parent && Length( children ) > 0 )
	
								for eachChild in children
	
									nodesList = List.SetAdd( nodesList, eachChild )
	
								end
	
							end
						end
						
					end
				else	
					nodesList = children
				end
	
			else
	
				nodesList = children
	
			end
	
			
			if Length(children) > 0
			
				fileName = original.pName 
				if(Length(fileName) > 150)
					filename = Str.Hyphenate(fileName, 150)[1]
				end
				if IsDefined(originalcpy)
					dirName = fileName
				else
					dirName = fileName + " " + release.pName
				end	
	
				//TL Replace unnecessary symbols
				String      search = "<[\|/:@*@?@<@>]+>"
				String      change = '-'
				PatFind     finder = Pattern.CompileFind( search )
				PatChange   replacer = Pattern.CompileChange( change )
				if IsDefined(Pattern.Find( dirName, finder ))
					dirName = Pattern.Change( dirName, finder, replacer )
				end
	
				pathName = Str.Format( "%1%2%3", outputPath, dirName, File.Separator() )
		
				status = File.Exists( pathName )
				if !status
					status = File.Create( pathName )
					if !status
						result.OK = FALSE
						result.errMsg = Str.Format( [COMPRESSION_ERRMSG.CouldNotCreatePath], pathName )
						return result
					end
				end
		
				pathName = pathName[:-1]
			end
			result.fileSize = 0
			Integer i
			List subfiles = copySubDocuments(prgCtx, original, result, verType, pathName, outputPath, useTransRenditions, renderExt, nodesList)
			if Length(subfiles) >0
				for i = 1 to Length (subfiles)
					if ( subfiles[i].ok )
						RecArray.AddRecord( attachments, { subfiles[i].filepath, $WebDSP.MimeTypePkg.GetFileExtMIMEType( generation.pExAtt1 ), subfiles[i].fileName, UNDEFINED, UNDEFINED, subfiles[i].fileSize, subfiles[i].OK  } )
						result.attachments = attachments
				    end
			     end 
		     end       
		             
			return result
		end
		
		function Assoc copyDocuments(Object prgCtx, DAPINode child, String verType, String pathName, Boolean useTransRenditions, String RenderExt, Assoc result)
			Assoc copyData = $Transmittal.Utils.CopyToZipDirectory(prgCtx, \
																 child, \
																 child.pVersionNum, \
																 verType, \
																 pathName, \
																 useTransRenditions, \
																 renderExt )
			if copyData.OK
				result.fileSize += copyData.fileSize
			else
				result.OK = false
				result.ErrMsg = child.pName +"-"+ copyData.ErrMsg+","			
			end
		return copyData	
		end
	
		function copySubDocuments(Object prgCtx, DAPINode original, Assoc result, String verType, String pathName,String outputPath, Boolean useTransRenditions, String RenderExt, List nodesList)
			DAPINode release	= undefined
			List children		= {}
			Dynamic status		= undefined
			String dirName		= ""
			String pathName1    = ""
			List subDocuments
			Integer i=0,j=0
			Assoc retval 
			List fileList
				
			if result.ok
				DAPINode child		
				for child in nodesList
					if child.pSubType == $TypeCompoundDoc					
						// There is a single container node in the release
						
						DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID,child.pID ) 
						RecArray children= DAPI.ListContents( prgCtx.DapiSess(),node.pVolumeId,node.pId,"WebNodes","",$PSee )
						pathName1=Str.Format( "%1%2%3", pathName, child.pName, File.Separator() )
						Dynamic status = File.Exists( pathName1 )	
							if !status
								status = File.Create( pathName1 )
							end						
							for i=1 to  Length(children)
							
								if(children[i].SubType == 136)
								
								String 	pathName2 =Str.Format( "%1%2%3", pathName1, children[i].Name, File.Separator() )					
									
									recursiveCD(prgCtx,children[i].DATAID,pathName2,verType,useTransRenditions,renderExt,result)
								else
								DAPINODE cnode  = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID,children[i].DATAID )
								
								
								
							 retval = copyDocuments(prgCtx, cnode, verType, pathName1, useTransRenditions, renderExt, result)
							 fileList = {@fileList, retval} 	
								end
							
							
							end
					
					else
						retval = copyDocuments(prgCtx, child, verType, pathName, useTransRenditions, renderExt, result)
						fileList = {@fileList, retval} 
					end
				end
			end
			return fileList
		end
	
		function recursiveCD(Object prgCtx,Integer dataid =undefined ,String path =undefined,String verType =undefined,Boolean useTransRenditions=false,String renderExt =undefined,Assoc res =undefined)
			Assoc retval	
			String query 
			Dynamic dbSession = prgCtx.fDBConnect.fConnection
			DAPINode childp	
			Dynamic result
			Integer i
			Dynamic status = File.Exists( path )	
			if !status
				status = File.Create( path )
			end	
			query = "select *  from DTree where  ParentID=:A1"
			result = CAPI.Exec(dbSession, query,dataid)
			if Length(result)>0
			 
			 for i=1 to Length(result)
			 	dataid = result[i].DataId
			 	if(result[i].SubTYpe==136)
			 	path = Str.Format( "%1%2%3", path, result[i].Name, File.Separator() )
			 	end
				 recursiveCD(prgCtx,result[i].DataId,path,verType,useTransRenditions,renderExt,res)
			 end
			
			else
				If IsDefined(childp)
					childp =DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID,dataid ) 
					retval = copyDocuments(prgCtx, childp, verType, path, useTransRenditions, renderExt, res)
				end
			end
			return retval
		end
	
	endscript

end

