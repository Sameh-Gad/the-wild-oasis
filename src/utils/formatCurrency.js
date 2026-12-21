const dollarFormatter = new Intl.NumberFormat("en-US", {
    style: "currency",
    currency: "USD",
});
const wholeDollarFormatter = new Intl.NumberFormat("en-US", {
    style: "currency",
    currency: "USD",
    maximumFractionDigits: 0,
});

export function formatCurrency(amount, options = {}) {
    const numericAmount = Number(amount);
    const formatter =
        options.maximumFractionDigits === undefined
            ? dollarFormatter
            : options.maximumFractionDigits === 0
              ? wholeDollarFormatter
              : new Intl.NumberFormat("en-US", {
                    style: "currency",
                    currency: "USD",
                    ...options,
                });

    return formatter.format(Number.isFinite(numericAmount) ? numericAmount : 0);
}
