# Film Equipment Rental

This project implements a blockchain-based equipment rental platform for film production companies. Built with Clarity smart contracts, it handles inventory tracking, reservation management, and automated availability updates.

The contract uses efficient map structures to store equipment details (name, category, daily rates) and manages rental reservations with start/end dates and cost calculations. Only the contract owner can register equipment, while any user can create reservations for available items. The system automatically marks equipment as unavailable during active rentals and restores availability when reservations complete.

Core functionality includes equipment registration with customizable rates, reservation creation with date validation, and completion handling that updates both reservation status and equipment availability. This provides production companies with a transparent, immutable record of all rental transactions and equipment usage.
