import * as blessed from 'blessed';
import { getBackgrounds } from './backgrounds';
import { createMenu } from './ui/menu';
import * as path from 'path';
import * as fs from 'fs';
import { execSync } from 'child_process';

const screen = blessed.screen({
  smartCSR: true,
  title: 'Background Picker'
});

const backgroundsDir = path.join(process.env.HOME || '/home/vedu', 'Backgrounds');
const backgrounds = getBackgrounds(backgroundsDir);

if (backgrounds.length === 0) {
  console.log('No backgrounds found in:', backgroundsDir);
  process.exit(1);
}

const infoBox = blessed.box({
  parent: screen,
  bottom: 0,
  left: 'center',
  width: '50%',
  height: 3,
  content: '{center}Use ↑↓ to navigate, Enter to select, q to quit{/center}',
  tags: true,
  border: { type: 'line' },
  style: { border: { fg: 'green' } }
});

createMenu(screen, backgrounds, (bg) => {
  try {
    // For GNOME
    execSync(`gsettings set org.gnome.desktop.background picture-uri "file://${bg.path}"`);
    
    blessed.message({
      parent: screen,
      top: 'center',
      left: 'center',
      width: '50%',
      height: 5,
      border: { type: 'line' },
      style: { border: { fg: 'green' } },
      content: `{center}{green-fg}Background set to:\n${bg.name}{/green-fg}{/center}`,
      tags: true
    });
    
    setTimeout(() => process.exit(0), 1500);
  } catch (error) {
    console.error('Error setting background:', error);
  }
});

screen.render();