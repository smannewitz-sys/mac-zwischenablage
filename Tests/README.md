# Tests

Ab Meilenstein M2: XCTest für die Verlaufslogik.

Pflichtfälle:
- Der 11. Eintrag verdrängt den ältesten nicht angepinnten.
- Angepinnte Einträge werden nie verdrängt.
- Ein 6. Pin wird abgelehnt.
- Duplikate wandern nach oben statt doppelt zu erscheinen.
- Als vertraulich/transient markierte Inhalte werden ignoriert.
- Pins überstehen einen Neustart.
