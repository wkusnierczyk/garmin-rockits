import Toybox.Lang;
import Toybox.Sensor;


// Premium's answers to what differs between the builds; Lite's are in source/edition. The
// development build excludes this one and has its own.
(:premium)
module Edition {

    function isPremium() as Boolean {
        return true;
    }

    function label() as String {
        return "PREMIUM";
    }

    function hasAccelerometer() as Boolean {
        return Sensor has :registerSensorDataListener;
    }

    // Whether the watch has a touch screen, for the Touch control mode (6.6): six of the products
    // listed have none. The build-time fact, so that a player who turned touch off keeps the mode
    // (#148); not isTouchScreen, which is false then.
    function hasTouchScreen() as Boolean {
        return Layouts.touchScreen();
    }

    function config() as Config {
        return new PremiumConfig();
    }

    function shield() as NoShield {
        return new Shield();
    }

    function autopilot() as NoAutopilot {
        return new Autopilot();
    }

    function rockPhysics() as NoRockPhysics {
        return new RockPhysics();
    }

    function selfHit() as NoSelfHit {
        return new SelfHit();
    }

    function motion() as NoMotion {
        return new Motion();
    }

    function probe() as NoProbe {
        return new NoProbe();
    }

}
