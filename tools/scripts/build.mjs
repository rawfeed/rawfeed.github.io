// author: William C. Canin
import { build as esbuild } from 'esbuild';
import { execa } from 'execa';
import { promises as fs } from 'fs';
import { glob } from 'glob';
import { minify as htmlMinify } from 'html-minifier-terser';
import kleur from 'kleur';

const buildDir = '_site';

async function syncProjectVersions() {
  const projects = ['rawfeed-astro', 'rawfeed-jekyll', 'rawfeed-hugo', 'rawfeed-11ty'];
  const headers = { Accept: 'application/vnd.github+json' };
  if (process.env.GITHUB_TOKEN) headers.Authorization = 'Bearer ' + process.env.GITHUB_TOKEN;

  const versions = await Promise.all(projects.map(async project => {
    const response = await fetch('https://api.github.com/repos/rawfeed/' + project + '/releases/latest', {
      headers,
      signal: AbortSignal.timeout(15_000),
    });
    if (!response.ok) throw new Error(project + ': GitHub returned HTTP ' + response.status);
    const { tag_name: tag } = await response.json();
    if (typeof tag !== 'string' || !/^v?\d+\.\d+\.\d+$/.test(tag)) {
      throw new Error(project + ': unexpected release tag ' + tag);
    }
    return [project, tag.replace(/^v?/, 'v')];
  }));
  await fs.writeFile('_data/project_versions.json', JSON.stringify(Object.fromEntries(versions), null, 2) + '\n');
}

// Minifies all JavaScript files in the build directory
async function minifyJavaScript() {
  console.log(kleur.yellow('Minifying JavaScript files...'));
  try {
    const jsFiles = await glob(`${buildDir}/assets/js/**/*.js`);
    if (jsFiles.length === 0) {
      console.log(kleur.gray('No JavaScript files found to minify.'));
      return;
    }

    await esbuild({
      entryPoints: jsFiles,
      outdir: `${buildDir}/assets/js`,
      minify: true,
      allowOverwrite: true,
      bundle: false, // Minify files individually
    });

    console.log(kleur.green('JavaScript minified successfully!'));
  } catch (error) {
    console.error(kleur.red('Error minifying JavaScript:'), error);
    throw error; // Propagate the error to stop the script
  }
}

// Minifies all HTML files in the build directory
async function minifyHtml() {
  console.log(kleur.yellow('Minifying HTML files...'));
  try {
    const htmlFiles = await glob(`${buildDir}/**/*.html`);
    if (htmlFiles.length === 0) {
      console.log(kleur.gray('No HTML files found to minify.'));
      return;
    }

    const minifyPromises = htmlFiles.map(async (file) => {
      const content = await fs.readFile(file, 'utf8');
      const minifiedContent = await htmlMinify(content, {
        collapseWhitespace: true,
        removeComments: true,
        minifyCSS: true,
        minifyJS: true,
      });
      await fs.writeFile(file, minifiedContent);
    });

    await Promise.all(minifyPromises);
    console.log(kleur.green('Minified HTML successfully!'));
  } catch (error) {
    console.error(kleur.red('Error minifying HTML:'), error);
    throw error;
  }
}

// Main function that orchestrates the build process
async function main() {
  console.log(kleur.cyan('Starting the build process...'));
  try {
    console.log(kleur.blue('Fetching project releases from GitHub...'));
    await syncProjectVersions();
    console.log(kleur.blue('Running the Jekyll build...'));
    await execa('npm', ['run', 'jekyll:build'], { stdio: 'inherit' });
    console.log(kleur.green('Jekyll build complete'));
    // Upstream Jekyll docs still reference this installer URL.
    await fs.mkdir(`${buildDir}/rawfeed-jekyll`, { recursive: true });
    await fs.copyFile(`${buildDir}/install/rawfeed-jekyll.sh`, `${buildDir}/rawfeed-jekyll/setup.sh`);

    // Perform minification in parallel
    await Promise.all([
      minifyJavaScript(),
      minifyHtml()
    ]);

    console.log(kleur.bold().bgGreen('\n Build completed successfully!\n'));
  } catch (error) {
    console.error(kleur.bold().bgRed('\n An error occurred during build.\n'), error.shortMessage || error);
    process.exit(1); // Terminates the process with an error code (1)
  }
}

main();
