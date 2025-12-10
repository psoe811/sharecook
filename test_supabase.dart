import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  print('Initializing Supabase...');
  
  await Supabase.initialize(
    url: 'https://zmkonnesatghhxwmujxa.supabase.co',
    anonKey: 'REMOVED_SUPABASE_ANON_KEY',
  );
  
  print('Testing Supabase connection...');
  
  try {
   
    final response = await Supabase.instance.client
        .from('recipes')
        .select('count')
        .single();
    
    print('Connected to Supabase');
    print('Total recipes: $response');
    
    
    final recipe = await Supabase.instance.client
        .from('recipes')
        .select()
        .eq('id', '11111111-1111-1111-1111-111111111111')
        .single();
    
    print('\n Recipe loaded:');
    print('Name: ${recipe['name']}');
    print('Image URLs: ${recipe['image_urls']}');
    print('Full data: $recipe');
    
  } catch (e) {
    print('Error: $e');
  }
}