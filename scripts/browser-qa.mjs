import http from "http";
import path from "path";
import { createReadStream } from "fs";
import { promises as fs } from "fs";
import { chromium } from "playwright";

const root = process.cwd();
const qaDir = path.join(root, "qa");
const htmlPath = path.join(root, "index.html");
const runtimeContractPath = path.join(root, "contracts", "teddy-runtime-contract.json");
const reportPath = path.join(qaDir, "local-browser-qa-report.json");
const screenshotPath = path.join(qaDir, "local-browser-qa-full.png");
const heroScreenshotPath = path.join(qaDir, "local-browser-qa-hero.png");
const testimonialScreenshotPath = path.join(qaDir, "local-browser-qa-testimonials.png");

const mimeTypes = {
  ".css": "text/css; charset=utf-8",
  ".gif": "image/gif",
  ".html": "text/html; charset=utf-8",
  ".jpg": "image/jpeg",
  ".jpeg": "image/jpeg",
  ".js": "application/javascript; charset=utf-8",
  ".json": "application/json; charset=utf-8",
  ".png": "image/png",
  ".svg": "image/svg+xml",
  ".ttf": "font/ttf",
  ".txt": "text/plain; charset=utf-8",
  ".webp": "image/webp",
  ".woff": "font/woff",
  ".woff2": "font/woff2",
};

function normalizePrice(value) {
  return String(value).replace(/\s+/g, "").replace(/\.00\b/g, "");
}

function logResult(results, name, pass, details) {
  results.push({ name, pass, details });
  console.log(`${pass ? "✅" : "❌"} ${name}: ${details}`);
}

async function ensureFile(filePath) {
  await fs.access(filePath);
}

async function startStaticServer() {
  const server = http.createServer(async (req, res) => {
    try {
      const requestUrl = new URL(req.url || "/", "http://127.0.0.1");
      if (requestUrl.pathname === "/.netlify/functions/buy-now") {
        const headers = {
          "Access-Control-Allow-Origin": "*",
          "Access-Control-Allow-Headers": "Content-Type",
          "Content-Type": "application/json; charset=utf-8",
        };

        if (req.method === "OPTIONS") {
          res.writeHead(200, headers);
          res.end("");
          return;
        }

        if (req.method !== "POST") {
          res.writeHead(405, headers);
          res.end(JSON.stringify({ error: "Method not allowed" }));
          return;
        }

        const body = await new Promise((resolve, reject) => {
          let buffer = "";
          req.on("data", (chunk) => {
            buffer += chunk;
          });
          req.on("end", () => resolve(buffer));
          req.on("error", reject);
        });

        const { amountUSD } = JSON.parse(body || "{}");
        const authorizedTiers = [19, 29, 59, 99];
        const targetTier = authorizedTiers.reduce((prev, curr) =>
          Math.abs(curr - amountUSD) < Math.abs(prev - amountUSD) ? curr : prev
        );

        res.writeHead(200, headers);
        res.end(JSON.stringify({ exchangeUrl: `/mock-checkout?amount=${targetTier}` }));
        return;
      }

      if (requestUrl.pathname === "/mock-checkout") {
        res.writeHead(200, { "Content-Type": "text/html; charset=utf-8" });
        res.end(`<!doctype html><html><body data-checkout-mock="true">Mock checkout for ${requestUrl.searchParams.get("amount") || "unknown"}</body></html>`);
        return;
      }

      const requestPath = decodeURIComponent(requestUrl.pathname === "/" ? "/index.html" : requestUrl.pathname);
      const absolutePath = path.resolve(root, `.${requestPath}`);
      if (!absolutePath.startsWith(root)) {
        res.writeHead(403);
        res.end("Forbidden");
        return;
      }

      let finalPath = absolutePath;
      const stat = await fs.stat(finalPath).catch(() => null);
      if (!stat) {
        res.writeHead(404);
        res.end("Not Found");
        return;
      }

      if (stat.isDirectory()) {
        finalPath = path.join(finalPath, "index.html");
      }

      const ext = path.extname(finalPath).toLowerCase();
      res.writeHead(200, { "Content-Type": mimeTypes[ext] || "application/octet-stream" });
      createReadStream(finalPath).pipe(res);
    } catch (error) {
      res.writeHead(500);
      res.end(`Server error: ${error.message}`);
    }
  });

  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  const address = server.address();
  return {
    server,
    url: `http://127.0.0.1:${address.port}/index.html`,
  };
}

async function main() {
  await ensureFile(htmlPath);
  await ensureFile(runtimeContractPath);
  await fs.mkdir(qaDir, { recursive: true });

  const runtimeContract = JSON.parse(await fs.readFile(runtimeContractPath, "utf8"));
  const checkedPrice = `$${runtimeContract.locked_pricing.shown_total_checked}`;
  const uncheckedPrice = `$${runtimeContract.locked_pricing.shown_total_unchecked}`;

  const results = [];
  const consoleErrors = [];
  const pageErrors = [];

  const { server, url } = await startStaticServer();
  let browser;

  try {
    browser = await chromium.launch({ headless: true });
    const context = await browser.newContext({
      viewport: { width: 390, height: 844 },
      deviceScaleFactor: 2,
    });
    const page = await context.newPage();

    page.on("console", (message) => {
      if (message.type() === "error") {
        consoleErrors.push(message.text());
      }
    });
    page.on("pageerror", (error) => {
      pageErrors.push(error.message);
    });

    await page.goto(url, { waitUntil: "domcontentloaded" });
    await page.waitForLoadState("networkidle").catch(() => {});
    await page.waitForTimeout(500);

    const bundleOptions = await page.locator("#size-bundle2 option").count();
    const singleOptions = await page.locator("#size-single option").count();
    logResult(
      results,
      "Offer selectors",
      bundleOptions > 0 && singleOptions > 0,
      `bundle options=${bundleOptions}, single options=${singleOptions}`
    );

    const checkoutOrderPass = await page.evaluate(() => {
      const orderBump = document.getElementById("order-bump-section");
      const cta = document.getElementById("product-checkout-btn");
      const shipping = document.querySelector(".shipping-checkpoints");
      if (!orderBump || !cta || !shipping) {
        return false;
      }
      return (
        !!(orderBump.compareDocumentPosition(cta) & Node.DOCUMENT_POSITION_FOLLOWING) &&
        !!(cta.compareDocumentPosition(shipping) & Node.DOCUMENT_POSITION_FOLLOWING)
      );
    });
    logResult(
      results,
      "Checkout order",
      checkoutOrderPass,
      "expected order bump -> CTA -> shipping"
    );

    const orderBumpChecked = await page.locator("#orderBumpCheck").isChecked();
    let currentPrice = normalizePrice(await page.locator("#product-total-price").innerText());
    const defaultPricePass = orderBumpChecked && currentPrice === checkedPrice;
    logResult(
      results,
      "Default order bump state",
      defaultPricePass,
      `checked=${orderBumpChecked}, total=${currentPrice}, expected=${checkedPrice}`
    );

    await page.locator("#orderBumpCheck").uncheck();
    await page.waitForTimeout(150);
    const uncheckedTotal = normalizePrice(await page.locator("#product-total-price").innerText());
    await page.locator("#orderBumpCheck").check();
    await page.waitForTimeout(150);
    const recheckedTotal = normalizePrice(await page.locator("#product-total-price").innerText());
    logResult(
      results,
      "Order bump price toggle",
      uncheckedTotal === uncheckedPrice && recheckedTotal === checkedPrice,
      `unchecked=${uncheckedTotal}, rechecked=${recheckedTotal}`
    );

    const firstFaq = page.locator("#faq-section-teddy details").first();
    await firstFaq.locator("summary").click();
    await page.waitForTimeout(150);
    const faqOpened = await firstFaq.evaluate((node) => node.hasAttribute("open"));
    await firstFaq.locator("summary").click();
    await page.waitForTimeout(150);
    const faqClosed = !(await firstFaq.evaluate((node) => node.hasAttribute("open")));
    logResult(results, "FAQ interaction", faqOpened && faqClosed, `opened=${faqOpened}, closed=${faqClosed}`);

    const testimonialSection18 = page.locator("#kt-testimonials-section");
    const testimonialSection15 = page.locator("#custom-reviews-section");
    const testimonial18Count = await testimonialSection18.count();
    const testimonial15Count = await testimonialSection15.count();
    if (testimonial18Count > 0) {
      const hiddenBefore = await page.locator("#kt-testimonials-section .kt-hidden").count();
      const loadMoreButton = page.locator("#kt-load-more-btn");
      await loadMoreButton.click();
      await page.waitForTimeout(150);
      const hiddenAfter = await page.locator("#kt-testimonials-section .kt-hidden").count();
      logResult(
        results,
        "Testimonials load more",
        hiddenBefore > 0 && hiddenAfter === 0,
        `hidden before=${hiddenBefore}, hidden after=${hiddenAfter}`
      );
    } else {
      logResult(
        results,
        "Testimonials section selection",
        testimonial15Count === 1 && testimonial18Count === 0,
        testimonial15Count === 1 ? "section 15 custom reviews present" : "no testimonial section found"
      );
    }

    const criticalImages = await page.evaluate(() => {
      const selectors = [
        "#single-card-image",
        "#order-bump-section img",
        ".product__media img",
      ];
      const images = selectors.flatMap((selector) => Array.from(document.querySelectorAll(selector)));
      return images.slice(0, 6).map((img) => ({
        src: img.getAttribute("src"),
        complete: img.complete,
        naturalWidth: img.naturalWidth,
      }));
    });
    const imagePass = criticalImages.length >= 3 && criticalImages.every((img) => img.complete && img.naturalWidth > 0);
    logResult(results, "Critical images loaded", imagePass, JSON.stringify(criticalImages.slice(0, 3)));

    await page.screenshot({ path: screenshotPath, fullPage: true });
    // Capture the outer product-info wrapper to avoid brittle ID coupling with inner sticky containers.
    await page.locator("product-info.main-product__info-container").screenshot({ path: heroScreenshotPath });
    if (testimonial18Count > 0) {
      await page.locator("#kt-testimonials-section").screenshot({ path: testimonialScreenshotPath });
    } else if (testimonial15Count > 0) {
      await page.locator("#custom-reviews-section").screenshot({ path: testimonialScreenshotPath });
    }

    logResult(
      results,
      "Browser console clean",
      consoleErrors.length === 0 && pageErrors.length === 0,
      `console errors=${consoleErrors.length}, page errors=${pageErrors.length}`
    );

    const passed = results.every((result) => result.pass) && consoleErrors.length === 0 && pageErrors.length === 0;
    const report = {
      passed,
      url,
      results,
      consoleErrors,
      pageErrors,
      screenshots: [screenshotPath, heroScreenshotPath, testimonialScreenshotPath],
    };
    await fs.writeFile(reportPath, `${JSON.stringify(report, null, 2)}\n`, "utf8");

    if (!passed) {
      process.exitCode = 1;
    }
  } finally {
    if (browser) {
      await browser.close();
    }
    await new Promise((resolve, reject) => {
      server.close((error) => {
        if (error) {
          reject(error);
          return;
        }
        resolve();
      });
    });
  }
}

main().catch((error) => {
  console.error(`Browser QA failed: ${error.message}`);
  process.exit(1);
});
