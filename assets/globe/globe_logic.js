let world;
const markers = [];

// Logger bridge to Flutter
function log(msg) {
    console.log(msg);
    if (window.FlutterChannel) {
        window.FlutterChannel.postMessage(JSON.stringify({ type: 'log', message: msg }));
    }
}

log('JS: Globe script starting...');

window.addMarkers = function(data, isBase64) {
    log('JS: addMarkers triggered. isBase64: ' + isBase64);
    if (!world) {
        log('JS ERROR: World not initialized');
        return;
    }
    try {
        let eventsJson = data;
        if (isBase64) {
            // Decode base64 and handle UTF-8 correctly
            const binaryString = window.atob(data);
            const bytes = new Uint8Array(binaryString.length);
            for (let i = 0; i < binaryString.length; i++) {
                bytes[i] = binaryString.charCodeAt(i);
            }
            eventsJson = new TextDecoder().decode(bytes);
        }

        let newMarkers;
        if (typeof eventsJson === 'string') {
            newMarkers = JSON.parse(eventsJson);
        } else {
            newMarkers = eventsJson;
        }

        log('JS: Received ' + newMarkers.length + ' markers');

        // Ensure lat/lng are actual numbers and not zero/null
        const validMarkers = newMarkers.map(m => ({
            ...m,
            lat: parseFloat(m.lat),
            lng: parseFloat(m.lng)
        })).filter(m => !isNaN(m.lat) && !isNaN(m.lng) && (m.lat !== 0 || m.lng !== 0));

        log('JS: Validated ' + validMarkers.length + ' markers');

        if (validMarkers.length > 0) {
            log('JS SAMPLE: ' + JSON.stringify(validMarkers[0]));
        }

        // Use a timeout to ensure Three.js is ready for update if needed
        setTimeout(() => {
            world.htmlElementsData(validMarkers);
            log('JS: htmlElementsData update command executed');
        }, 100);
    } catch (e) {
        log('JS PARSE ERROR: ' + e.message);
    }
};

try {
    log('JS: Initializing Globe Engine...');
    world = Globe({ rendererConfig: { alpha: true, antialias: true } })
      (document.getElementById('globeViz'))
      .backgroundColor('rgba(0,0,0,0)')
      .globeImageUrl('https://unpkg.com/three-globe/example/img/earth-night.jpg')
      .bumpImageUrl('https://unpkg.com/three-globe/example/img/earth-topology.png')
      .showAtmosphere(true)
      .atmosphereColor('#2f81f7')
      .htmlElement(d => {
        const el = document.createElement('div');
        // Explicitly enable interaction
        el.style.pointerEvents = 'auto';
        el.style.cursor = 'pointer';
        el.style.width = '40px'; // Larger hit area for mobile
        el.style.height = '40px';
        el.style.display = 'flex';
        el.style.alignItems = 'center';
        el.style.justifyContent = 'center';

        const handleInteraction = (e) => {
            e.stopPropagation();
            console.log('JS: DIRECT INTERACTION ON MARKER: ' + d.id);
            log('JS: Marker clicked! ID: ' + d.id);
            if (window.FlutterChannel) {
                window.FlutterChannel.postMessage(JSON.stringify({
                    type: 'markerClick',
                    id: d.id
                }));
            }
        };

        // Add both click and touch listeners for mobile compatibility
        el.addEventListener('click', handleInteraction);
        el.addEventListener('touchstart', (e) => {
            // Only handle touchstart if it's a single touch to avoid interference with globe rotation
            if (e.touches.length === 1) {
                handleInteraction(e);
            }
        });

        el.innerHTML = `
          <div class="pulse-marker" style="
            width: 14px;
            height: 14px;
            background: ${d.color};
            border-radius: 50%;
            box-shadow: 0 0 12px ${d.color}, 0 0 24px ${d.color};
            border: 2px solid white;
            pointer-events: none; /* Let parent handle clicks */
          "></div>
        `;
        return el;
      });

    world.controls().autoRotate = true;
    world.controls().autoRotateSpeed = 0.5;
    world.controls().enableDamping = true;

    log('JS: Globe Engine Ready');
} catch (e) {
    log('JS CRITICAL ERROR: ' + e.message);
}
