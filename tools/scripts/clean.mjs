import { deleteAsync } from 'del';
import kleur from 'kleur';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../..', import.meta.url));
const cache = ['.jekyll-metadata', '.jekyll-cache', '.sass-cache', '_site'];
const [mode, extra] = process.argv.slice(2);

if (extra !== undefined || !['--cache', '--all'].includes(mode)) {
  console.error('Usage: node tools/scripts/clean.mjs --cache | --all');
  process.exitCode = 1;
} else {
  const paths = mode === '--all' ? [...cache, 'node_modules', '.bundle-cache'] : cache;
  try {
    const removed = await deleteAsync(paths, { cwd: root });
    console.log(kleur.green(removed.length ? 'Removed generated files:' : 'No generated files to clean.'));
    for (const path of removed) console.log(path);
  } catch (error) {
    console.error(kleur.red('Jekyll cleanup failed:'), error.message);
    process.exitCode = 1;
  }
}
