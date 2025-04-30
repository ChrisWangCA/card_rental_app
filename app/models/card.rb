class Card < ApplicationRecord
    belongs_to :client, optional: true
end
