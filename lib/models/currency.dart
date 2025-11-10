class CurrencyService {
  static final Map<String, double> exchangeRates = {
    'INR': 1.0,    
    'USD': 0.012,  
    'EUR': 0.011,  
    
  };

  static String getCurrencySymbol(String currencyCode) {
    switch (currencyCode) {
      case 'USD': return '\$';
      case 'EUR': return '€';
      case 'INR': return '₹';
      default: return '₹';
    }
  }

  static double convertAmount(double amount, String fromCurrency, String toCurrency) {
    double amountInINR = amount / exchangeRates[fromCurrency]!;
    return amountInINR * exchangeRates[toCurrency]!;
  }
}