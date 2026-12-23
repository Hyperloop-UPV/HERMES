# Description of meeting with control subsystem

Attendees:
 - Víctor López Cortés, creator of hermes
 - Jordi Cortés, control subsystem member making the control system for propulsion
 - Juan Esteban Velasco Parra, control subsystem member making the control system for levitation
 - Vicent, control subsystem member making the control system for the booster

## What to discuss
 - What we want to simulate
 - How we want to simulate it

### If we want to simulate the plant of the control system, in our case, some physical properties of the POD:
 - The core simulator doesn't care about the raw data
 - We would need to simulate the sensors to send data to the boards we're also simulating
 - How do we interact from the plugin with Matlab/Simulink?
 - Code generation output, how we can adapt to it

### Matlab/Simulink will most likely give us a model which is very heavy and will be good to get accurate info but what if we want to make a quick simulation to show it? Options:
 - We could do prerendered stepwise simulation (slow)
 - We could try to adapt the code so it runs faster at the cost of simulation accuracy which we might not care about in demos
