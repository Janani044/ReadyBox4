import 'package:material_ui/material_ui.dart';

/// Represents a detailed disaster preparedness and safety guide.
class DisasterGuide {
  const DisasterGuide({
    required this.id,
    required this.title,
    required this.summary,
    required this.icon,
    required this.beforeSteps,
    required this.duringSteps,
    required this.afterSteps,
  });

  final String id;
  final String title;
  final String summary;
  final IconData icon;
  final List<String> beforeSteps;
  final List<String> duringSteps;
  final List<String> afterSteps;

  static const List<DisasterGuide> defaults = [
    DisasterGuide(
      id: 'floods',
      title: 'Floods',
      summary: 'Move to higher ground and avoid floodwaters.',
      icon: Icons.flood_rounded,
      beforeSteps: [
        'Store important documents and electronics above ground level.',
        'Prepare sandbags and identify the nearest high ground route.',
        'Keep drinking water and flashlights ready in your ReadyBox.',
      ],
      duringSteps: [
        'Move immediately to higher ground if instructed or if water rises.',
        'Never walk, swim, or drive through moving floodwater.',
        'Turn off electricity and gas if safe to do so.',
      ],
      afterSteps: [
        'Return only after authorities declare the area safe.',
        'Avoid standing water due to hidden debris or live wires.',
        'Boil or disinfect water before drinking.',
      ],
    ),
    DisasterGuide(
      id: 'earthquakes',
      title: 'Earthquakes',
      summary: 'Drop, Cover, and Hold On during shaking.',
      icon: Icons.landslide_rounded,
      beforeSteps: [
        'Secure heavy shelves, appliances, and hanging frames to walls.',
        'Identify safe spots under sturdy tables away from windows.',
        'Keep sturdy shoes and a flashlight beside your bed.',
      ],
      duringSteps: [
        'Drop to your hands and knees, Cover your head and neck, and Hold On.',
        'Stay indoors away from glass, mirrors, and exterior walls.',
        'If outdoors, move to an open area clear of buildings and power lines.',
      ],
      afterSteps: [
        'Expect aftershocks and be ready to Drop, Cover, and Hold On again.',
        'Check for gas leaks, water damage, and electrical hazards.',
        'Use text messages instead of calls to keep lines clear.',
      ],
    ),
    DisasterGuide(
      id: 'cyclones',
      title: 'Cyclones',
      summary: 'Shelter indoors away from windows during high winds.',
      icon: Icons.cyclone_rounded,
      beforeSteps: [
        'Reinforce windows and secure loose outdoor items.',
        'Charge phones, power banks, and test your hand-crank radio.',
        'Stock 3 days of food, water, and emergency medications.',
      ],
      duringSteps: [
        'Stay indoors in the strongest interior room away from windows.',
        'Do not go outside during the calm eye of the storm.',
        'Monitor official weather alerts continuously.',
      ],
      afterSteps: [
        'Watch out for fallen power lines, broken glass, and damaged trees.',
        'Do not enter flooded roads or structurally damaged buildings.',
        'Report utility outages and hazards to local authorities.',
      ],
    ),
    DisasterGuide(
      id: 'fires',
      title: 'Fires',
      summary: 'Evacuate quickly, stay low under smoke, and call for help.',
      icon: Icons.local_fire_department_rounded,
      beforeSteps: [
        'Install and test smoke alarms on every floor monthly.',
        'Plan and practice two escape routes from every room.',
        'Keep fire extinguishers accessible and know how to use them.',
      ],
      duringSteps: [
        'Stay low to the floor to avoid inhaling toxic smoke.',
        'Check closed doors with the back of your hand before opening.',
        'Evacuate immediately and never re-enter a burning building.',
      ],
      afterSteps: [
        'Stay outside at your meeting point until cleared by firefighters.',
        'Seek medical attention for any smoke inhalation or burns.',
        'Document damage carefully for insurance once safe.',
      ],
    ),
    DisasterGuide(
      id: 'landslides',
      title: 'Landslides',
      summary: 'Watch for warning signs on slopes and evacuate early.',
      icon: Icons.terrain_rounded,
      beforeSteps: [
        'Know whether your home or commute lies near steep slopes.',
        'Watch for new cracks in ground, tilting trees, or muddy runoff.',
        'Keep an evacuation bag ready during prolonged heavy rain.',
      ],
      duringSteps: [
        'Evacuate immediately if you hear rumbling or see shifting earth.',
        'Move away from the path of debris toward stable, higher ground.',
        'Curl into a tight ball and protect your head if escape is blocked.',
      ],
      afterSteps: [
        'Stay away from the slide area; secondary slides may follow.',
        'Check for damaged roads, bridges, and utility lines.',
        'Report missing persons or blocked routes to emergency services.',
      ],
    ),
    DisasterGuide(
      id: 'thunderstorms',
      title: 'Thunderstorms',
      summary: 'Go indoors and stay away from water and tall trees.',
      icon: Icons.thunderstorm_rounded,
      beforeSteps: [
        'Trim weak tree branches and secure loose patio items.',
        'Unplug sensitive electronics before severe storms arrive.',
        'Review local weather radar and lightning warnings.',
      ],
      duringSteps: [
        'Move indoors immediately when you hear thunder.',
        'Avoid plumbing, corded phones, and concrete walls or floors.',
        'Stay away from open fields, water, and isolated tall trees.',
      ],
      afterSteps: [
        'Wait 30 minutes after the last thunderclap before going outside.',
        'Avoid downed power lines and flooded streets.',
        'Check your home and neighbors for storm damage.',
      ],
    ),
    DisasterGuide(
      id: 'heatwaves',
      title: 'Heatwaves',
      summary: 'Stay hydrated, cool, and limit outdoor activity.',
      icon: Icons.wb_sunny_rounded,
      beforeSteps: [
        'Check fans, cooling systems, and window shading ahead of summer.',
        'Stock extra drinking water and oral rehydration salts.',
        'Identify nearby air-conditioned cooling centers.',
      ],
      duringSteps: [
        'Drink water regularly even if you do not feel thirsty.',
        'Avoid strenuous outdoor activity between 11 AM and 4 PM.',
        'Never leave children, elderly adults, or pets in parked cars.',
      ],
      afterSteps: [
        'Continue hydrating and rest in a cool environment.',
        'Watch for signs of heat exhaustion or heat stroke.',
        'Check on vulnerable neighbors and family members.',
      ],
    ),
  ];
}
