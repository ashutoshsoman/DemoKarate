package objects;

import com.intuit.karate.junit5.Karate;

class ObjectsTest {

    @Karate.Test
    Karate objectsApi() {
        return Karate.run("classpath:features/objects.feature");
    }
}
