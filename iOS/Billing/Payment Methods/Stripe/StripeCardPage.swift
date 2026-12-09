import Foundation

/// The page that hosts Stripe Elements
///
/// `window.bisquit` is the only thing the app talks to, every call returns a JSON string
enum StripeCardPage {
    static let html = """
    <!doctype html>
    <html>
    <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no">
    <style>
        :root { color-scheme: light dark; --height: 50px; }
        * { box-sizing: border-box; }
        html, body { margin: 0; background: transparent; }
        .row { display: flex; gap: 10px; margin-top: 10px; }
        .field {
            flex: 1;
            min-width: 0;
            height: var(--height);
            padding: 0 14px;
            display: flex;
            align-items: center;
            border-radius: 14px;
            background: rgba(120, 120, 128, 0.16);
        }
        .field > div { width: 100%; }
        .field:has(.StripeElement--invalid) { box-shadow: inset 0 0 0 1.5px #ff453a; }
        .field:has(.StripeElement--focus) { box-shadow: inset 0 0 0 1.5px #0a84ff; }
    </style>
    <script>
        const state = {
            version: 0,
            brand: "unknown",
            isNumberComplete: false,
            isExpiryComplete: false,
            isCVCComplete: false,
            isCVCFocused: false,
            error: null
        };
        
        const errors = {};
        let waiters = [];
        let stripe, number, expiry, cvc;
        
        const library = new Promise((resolve, reject) => {
            window.libraryLoaded = resolve;
            window.libraryFailed = () => reject(new Error("Stripe.js failed to load"));
        });
        
        library.catch(() => {});
        
        function publish(changes) {
            Object.assign(state, changes);
            state.version += 1;
            
            const pending = waiters;
            waiters = [];
            pending.forEach(resolve => resolve());
        }
        
        function style(dark, fontSize) {
            return {
                base: {
                    color: dark ? "#ffffff" : "#000000",
                    iconColor: dark ? "#ffffff" : "#000000",
                    fontFamily: "-apple-system, system-ui, sans-serif",
                    fontSize: `${fontSize}px`,
                    "::placeholder": { color: dark ? "#8e8e93" : "#6c6c70" }
                },
                invalid: { color: "#ff453a", iconColor: "#ff453a" }
            };
        }
        
        function observe(element, name, completeKey) {
            element.on("change", event => {
                errors[name] = event.error?.message ?? null;
                
                const changes = {
                    [completeKey]: event.complete,
                    error: errors.number ?? errors.expiry ?? errors.cvc ?? null
                };
                
                if (event.brand) changes.brand = event.brand;
                publish(changes);
            });
        }
        
        function ready(element) {
            return new Promise((resolve, reject) => {
                element.on("ready", resolve);
                element.on("loaderror", () => reject(new Error("Stripe Elements failed to load")));
            });
        }
        
        function result({ setupIntent, error }) {
            const intent = setupIntent ?? error?.setup_intent;
            const succeeded = intent?.status === "succeeded";
            
            return JSON.stringify({
                id: intent?.id ?? null,
                status: intent?.status ?? null,
                error: succeeded ? null : error?.message ?? null
            });
        }
        
        window.bisquit = {
            async setup(key, locale, dark, fontSize, height) {
                await library;
                document.documentElement.style.setProperty("--height", `${height}px`);
                
                stripe = Stripe(key, { locale });
                const elements = stripe.elements();
                const options = { style: style(dark, fontSize) };
                
                number = elements.create("cardNumber", { ...options, showIcon: true });
                expiry = elements.create("cardExpiry", options);
                cvc = elements.create("cardCvc", options);
                
                observe(number, "number", "isNumberComplete");
                observe(expiry, "expiry", "isExpiryComplete");
                observe(cvc, "cvc", "isCVCComplete");
                
                cvc.on("focus", () => publish({ isCVCFocused: true }));
                cvc.on("blur", () => publish({ isCVCFocused: false }));
                
                const loaded = Promise.all([number, expiry, cvc].map(ready));
                
                number.mount("#number");
                expiry.mount("#expiry");
                cvc.mount("#cvc");
                
                await loaded;
            },
            
            restyle(dark, fontSize, height) {
                document.documentElement.style.setProperty("--height", `${height}px`);
                [number, expiry, cvc].forEach(element => element?.update({ style: style(dark, fontSize) }));
            },
            
            async next(version) {
                if (state.version === version) {
                    await new Promise(resolve => {
                        waiters.push(resolve);
                        setTimeout(resolve, 2000);
                    });
                }
                
                return JSON.stringify(state);
            },
            
            async confirm(clientSecret) {
                return result(await stripe.confirmCardSetup(
                    clientSecret,
                    { payment_method: { card: number } },
                    { handleActions: false }
                ));
            },
            
            async authenticate(clientSecret) {
                return result(await stripe.handleNextAction({ clientSecret }));
            }
        };
    </script>
    <script async src="https://js.stripe.com/v3/" onload="libraryLoaded()" onerror="libraryFailed()"></script>
    </head>
    <body>
        <div class="field"><div id="number"></div></div>
        <div class="row">
            <div class="field"><div id="expiry"></div></div>
            <div class="field"><div id="cvc"></div></div>
        </div>
    </body>
    </html>
    """
}
