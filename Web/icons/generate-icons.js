const fs = require('fs');
const path = require('path');
const { createCanvas } = require('canvas');

const sizes = [72, 96, 128, 144, 152, 192, 384, 512];
const outputDir = path.join(__dirname);

function drawIcon(size) {
    const canvas = createCanvas(size, size);
    const ctx = canvas.getContext('2d');
    const center = size / 2;
    const radius = size * 0.39;

    // Background gradient
    const bgGradient = ctx.createLinearGradient(0, 0, size, size);
    bgGradient.addColorStop(0, '#0a1628');
    bgGradient.addColorStop(1, '#060b14');
    ctx.fillStyle = bgGradient;
    ctx.fillRect(0, 0, size, size);

    // Circle track
    ctx.beginPath();
    ctx.arc(center, center, radius, 0, Math.PI * 2);
    ctx.strokeStyle = '#1a2a44';
    ctx.lineWidth = size * 0.047;
    ctx.lineCap = 'round';
    ctx.stroke();

    // Progress arc (75%)
    const accentGradient = ctx.createLinearGradient(0, 0, size, size);
    accentGradient.addColorStop(0, '#64b5f6');
    accentGradient.addColorStop(1, '#90caf9');
    ctx.beginPath();
    ctx.arc(center, center, radius, -Math.PI / 2, Math.PI * 1.0);
    ctx.strokeStyle = accentGradient;
    ctx.lineWidth = size * 0.047;
    ctx.lineCap = 'round';
    ctx.stroke();

    // Play triangle
    const triangleSize = size * 0.18;
    ctx.fillStyle = accentGradient;
    ctx.beginPath();
    ctx.moveTo(center - triangleSize * 0.5, center - triangleSize * 0.6);
    ctx.lineTo(center + triangleSize * 0.7, center);
    ctx.lineTo(center - triangleSize * 0.5, center + triangleSize * 0.6);
    ctx.closePath();
    ctx.fill();

    // Rounded corners mask
    ctx.globalCompositeOperation = 'destination-in';
    const r = size * 0.195;
    ctx.beginPath();
    ctx.roundRect(0, 0, size, size, r);
    ctx.fill();

    return canvas;
}

async function generate() {
    for (const size of sizes) {
        const canvas = drawIcon(size);
        const buffer = canvas.toBuffer('image/png');
        const filename = `icon-${size}.png`;
        fs.writeFileSync(path.join(outputDir, filename), buffer);
        console.log(`Generated ${filename}`);
    }

    // Also create apple-touch-icon (180x180)
    const appleCanvas = drawIcon(180);
    fs.writeFileSync(path.join(outputDir, 'icon-180.png'), appleCanvas.toBuffer('image/png'));
    console.log('Generated icon-180.png (apple-touch-icon)');

    // Create maskable icon (512x512 with padding)
    const maskableCanvas = createCanvas(512, 512);
    const mctx = maskableCanvas.getContext('2d');
    const safeZone = 512 * 0.4; // 40% safe zone
    const iconSize = 512 - safeZone * 2;

    // Background
    const bgGradient = mctx.createLinearGradient(0, 0, 512, 512);
    bgGradient.addColorStop(0, '#0a1628');
    bgGradient.addColorStop(1, '#060b14');
    mctx.fillStyle = bgGradient;
    mctx.fillRect(0, 0, 512, 512);

    // Draw icon centered in safe zone
    const iconCanvas = drawIcon(iconSize);
    mctx.drawImage(iconCanvas, safeZone, safeZone);

    // Rounded corners for maskable
    mctx.globalCompositeOperation = 'destination-in';
    mctx.beginPath();
    mctx.roundRect(0, 0, 512, 512, 512 * 0.195);
    mctx.fill();

    fs.writeFileSync(path.join(outputDir, 'icon-512-maskable.png'), maskableCanvas.toBuffer('image/png'));
    console.log('Generated icon-512-maskable.png');

    console.log('\nAll icons generated in:', outputDir);
}

generate().catch(console.error);