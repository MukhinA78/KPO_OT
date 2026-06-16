import org.junit.Ignore;
import org.junit.runner.RunWith;
import org.junit.runners.Suite;
import org.junit.runners.Suite.SuiteClasses;

@Ignore("not ready yet")
@RunWith(Suite.class)
@SuiteClasses({ ExcelM.class, ExcelSG.class, ExcelWB.class })
public class ExcelTests {

}
