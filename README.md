# DS-Mini-Project-ECommerce-Analysis
The task is to analyze the company's product catalog, customer ratings, reviews, and sales data to derive valuable insights that can inform business decisions and strategies.

# Technology 
Postgresql, Lucid

# Features 
Analyze the Product Catalog: Conducting a basic analysis of the company's product offerings provides an initial understanding of the product catalog and insights into the performance of various products.

Explore the Relationships among Features

Discover Trends & Patterns in Purchases

Examine Customer Reviews to identify common themes, sentiments and areas of product improvement

Identify Geographic Regions with High Sales and Potential for Expansion 

# Process
### 1. Set up the Project: 

Set up database using Supporting_Queries_Table_Data_Creation.sql. Created the tables in PostgreSQL and inserted data into them. 
Created an ER diagram for given tables to understand the relationship amoung them. 


### 2. Analyzed the Product Catalog by answering following questions

* To identify the Top-3 selling categories (categories with the largest number of products sold).

* To identify the Top-5 best selling brands ("best selling" refers to the brands with the largest number of products sold).

* To identify products with low stock levels i.e. stock_quantity <10.

* To identify the mean pricing in various categories, subcategories, and brands respectively. 


### 3. Explored the Relationships among key Features: 

* Quality scores and sales performance:

Identified the number of units sold for each quality score.

For highest quality score, which is the highest-selling product category? 

* Quality scores and customer ratings:

Found out the average ratings for different quality scores. 

Found the orders where the product is rated above the average product quality score.

* Quality scores and supplier performance:

Explored how the supplier lead time affects the product quality scores and the product stock quantity.


### 4. Identified Geographic Regions with High Sales and Potential for Expansion.
This is achieved by analyzing and identifying geographic regions with high sales volumes and potential for expansion. For simplicity, It is assumed that if a state has fewer customers, it has more potential for expansion.


### 5. Examined Customer Reviews to identify common themes, sentiments and areas of product improvement. 
This was achieved for each product as follows:

* Convert sentences into words using unnest(string_to_array)

* Normalize words by lowering case, removing extra spaces and punctuation using regexp_replace.

* Filter out stop words

* count the word frequency

* Sort by most common words in descending order and using top 20 words only.


### 6. Discover Trends & Patterns in Purchases: 

* Identified Peak sales periods, ie. Months with the highest sales.

* Identified Popular product combinations. ie. created a list of product combinations that have been ordered together in the same order, along with the count of how many times each combination has been ordered.

* Identified Customer purchasing patterns by retrieving the customer ID, the number of distinct orders placed by each customer, and the average order value for each customer.

# Running the project 

1. Execute Supporting_Queries_Table_Data_Creation.sql file to create tables and insert data.
2. Exceute Supporting_Analysis_Queries.sql file to run and see analysis data.

