package SAPDMWFEXTENSION

public object AgentTaskWork inherits WEBWORK::WFTask::UserGroup

	override	String	fInboxGif = '16agenttask.gif'
	override	String	fSmallGif = '16agenttask.gif'
	override	Integer	fSubType = 10
	override	String	fTaskGif = 'agenttask.gif'
	override	Integer	fType = 1015


	override function Assoc GetDisplayInfo( \
		Object		prgCtx, \
		Record		task, \
		Dynamic		context = Undefined )
		
		Assoc		retVal
		Point		pos
		String		title
	
		Integer		truncLen = $WFMain.WFConst.kWFTruncLen
		
		
		if ( IsDefined( task.PAINTER ) )
			pos = task.PAINTER[ 1 ]
			
			context = task.PAINTER[ 2 ]
		end
		
		if ( IsDefined( context ) && ( Type( context ) == StringType ) )
			title = context
		else
			title = task.TITLE
		end
		
		if ( Length( title ) > truncLen )
			title = Str.Format( [WebWork_HTMLLabel.TruncateTitle_], title[ : truncLen ] )
		end
		
		retVal.Title = title
		retVal.Gif = .GetTaskGif( prgCtx, task )
		retVal.Position = pos
		
		return( retVal )
	end

	override function String GetTaskGif( \
		Object		prgCtx, \
		Record		taskRec )
		
		String		retVal = .fTaskGif
	
		return( retVal )
	end

end
