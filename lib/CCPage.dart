import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
class CurrencyConverter extends StatefulWidget
{
  const CurrencyConverter({super.key});
  @override
  State<CurrencyConverter> createState() => _CurrencyConverterState();
}
class _CurrencyConverterState extends State<CurrencyConverter> {
  String? fromCurrency;
  String? toCurrency;
  List<String>? currencyList;
  final TextEditingController fromController = TextEditingController();
  final TextEditingController toController = TextEditingController();
  Map<String, dynamic>? rates;
  Future<List<String>> fetchCurrencyList() async {
    final response = await http.get(Uri.parse('https://api.exchangerate-api.com/v4/latest/USD'));
    final data = jsonDecode(response.body);
    rates= data['rates'];
    return (data['rates'] as Map<String, dynamic>).keys.toList();
  }

  @override
  void dispose() {
    fromController.dispose();
    toController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    fetchCurrencyList().then((list) {
      setState(() {
        currencyList = list;
        fromCurrency = list.first;
        toCurrency = list.first;
      });
    });
  }

  @override
  Widget build(BuildContext context){
  return  Scaffold(backgroundColor: Colors.white,
  appBar: AppBar(
    title: const Text('Currency Converter'),
    backgroundColor: const Color.fromARGB(255, 4, 59, 223),
  ),
  body: Center(
    child: Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          // First row: TextField and Dropdown
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: TextField(
                  controller: fromController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Enter value',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 120,
                child: currencyList == null
                    ? const Center(child: CircularProgressIndicator())
                    : DropdownButton<String>(
                        isExpanded: true,
                        value: fromCurrency,
                        items: currencyList!.map((currency) {
                          return DropdownMenuItem<String>(
                            value: currency,
                            child: Text(currency),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            fromCurrency = value;
                            toController.clear(); // Clear the input field when currency changes
                          });
                        },
                      ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Second row: TextField and Dropdown
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: TextField(
                  controller: toController,
                  readOnly: true,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Converted value',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 120,
                child: currencyList == null
                    ? const Center(child: CircularProgressIndicator())
                    : DropdownButton<String>(
                        isExpanded: true,
                        value: toCurrency,
                        items: currencyList!.map((currency) {
                          return DropdownMenuItem<String>(
                            value: currency,
                            child: Text(currency),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            toCurrency = value;
                            toController.clear(); // Clear the output field when currency changes
                          });
                        },
                      ),
              ),
              
            ],
          ),
          const SizedBox(height: 24),
          ElevatedButton(
                onPressed: () {
                  double input = double.tryParse(fromController.text) ?? 0;
                  double fromRate = (rates![fromCurrency] as num).toDouble();
                  double toRate = (rates![toCurrency] as num).toDouble();
                  double converted = input / fromRate * toRate;
                  toController.text = converted.toStringAsFixed(2);
                },
                child: const Text('Convert'),
              ),
        ],
      ),
    ),
  ),
);
}
}
