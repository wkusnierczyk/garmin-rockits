import Toybox.Lang;
import Toybox.Sensor;
import Toybox.System;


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
    // listed have none.
    function hasTouchScreen() as Boolean {
        return System.getDeviceSettings().isTouchScreen;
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
