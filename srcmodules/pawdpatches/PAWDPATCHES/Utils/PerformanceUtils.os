package PAWDPATCHES::Utils

public object PerformanceUtils inherits PAWDPATCHES::PAWDPatchesRoot
	public		Assoc	performanceArr
	public		Assoc	performanceArrJSON
	
	public function String PerformanceResultToString( )
	
		Dynamic		event;	
		String		outStr;		
		for event in .performanceArrJSON
			if Str.Locate( event.Name, "_all" )
				outStr += '<span style="color:red;">' + event.Name + '</span> : ' + Str.String( event.Time ) + ' sec </BR></BR> '
			else	
				outStr += event.Name + " : " + Str.String( event.Time ) + " sec </BR> "			
			end		
		end		
		return Web.Escape( outStr )
	end
	
	public function Assoc PerformanceTest( String Event, Integer Time)
	
		//Assoc		rt = .performanceArr	
		Real		Elapsed_Time, t1, t2
		if IsDefined( .performanceArr.(Event) )
			t1 = .performanceArr.(Event).Time
			t2 = Time
			Elapsed_Time = ( t2 - t1 ) / 1000.0
			.performanceArr.(Event).Time =  Elapsed_Time
			.performanceArr.(Event).StopTick = Time
		else
			.performanceArr.(Event) = Assoc.CreateAssoc()
			.performanceArr.(Event).Name = Event
			.performanceArr.(Event).StartTick = Time
			.performanceArr.(Event).Time = Time
		end
		//rt = .performanceArr
		return Undefined
	end

	public function Assoc PerformanceTestJSON( String Event, Integer Time)
	
		//Assoc		rt = .performanceArrJSON	
		Real		Elapsed_Time, t1, t2
		if IsDefined( .performanceArrJSON.(Event) )
			t1 = .performanceArrJSON.(Event).Time
			t2 = Time
			Elapsed_Time = ( t2 - t1 ) / 1000.0
			.performanceArrJSON.(Event).Time =  Elapsed_Time
			.performanceArrJSON.(Event).StopTick = Time
		else
			.performanceArrJSON.(Event) = Assoc.CreateAssoc()
			.performanceArrJSON.(Event).Name = Event
			.performanceArrJSON.(Event).StartTick = Time
			.performanceArrJSON.(Event).Time = Time
		end
		//rt = .performanceArrJSON
		return Undefined
	end
end
