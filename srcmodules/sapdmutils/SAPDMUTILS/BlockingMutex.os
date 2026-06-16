package SAPDMUTILS

/**
 * 
 * This object impements a global mutex based on a name.  The mutex is 
 * BLOCKING.  You are returned either the frame if you got the lock
 * or Undefined if the lock is in use (only TryLockTimeout() method).
 * TryLock tries to get lock object for infinite time
 * 
 * The only script you should ever call is TryLock() or TryLockTimeout().  This creates a 
 * frame which you should store in a local variable.  When the variable
 * goes out of scope the lock is automatically released.
 * 
 * It is suggested that you use the name of the ospace and object for the 
 * name to be passed into new as it will be unique.
 * 
 * For request handlers that should only be run one at a time
 * 
 * Here is an example:
 * 
 * function TestSingleton()
 * 	Frame single = $sapdmutils.BlockingMutex.TryLock( "MyOspace::MyObject" )
 * 
 * 	if ( single )
 * 		echo( "Got the lock" )
 * 	else
 * 		echo( "The lock is taken" )
 * 	end
 * 
 * end // single goes out of scope and the lock is released.
 * 
 * You can explicitly release the lock by setting the frame variable to Undefined.
 * 
 * 
 * 
 * 
 */
public object BlockingMutex inherits SAPDMUTILS::SapdmutilsRoot


	public function Frame TryLock(String mutexName)
		Frame mtx = Undefined
		
		while (mtx == Undefined)
			mtx = $Kernel.Mutex.New(mutexName)
			
			if mtx == Undefined
				System.Sleep(100)
			end
		end
		
		return mtx
	end

	public function Frame TryLockTimeout(String mutexName, Integer seconds)
		Frame mtx = Undefined
		Integer	start = Date.Tick()
		
		while (mtx == Undefined && (Date.Tick() - start) <= seconds * 1000)
			mtx = $Kernel.Mutex.New(mutexName)
			
			if mtx == Undefined
				System.Sleep(100)
			end
		end
		
		return mtx
	end

end
