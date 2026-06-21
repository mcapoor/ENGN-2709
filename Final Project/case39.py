import matplotlib.pyplot as plt
import networkx as nx

G = nx.Graph()

G.add_node('bus1')
G.add_node('bus2')
G.add_node('bus3')
G.add_node('bus4')
G.add_node('bus5')
G.add_node('bus6')
G.add_node('bus7')
G.add_node('bus8')
G.add_node('bus9')
G.add_node('bus10')
G.add_node('bus11')
G.add_node('bus12')
G.add_node('bus13')
G.add_node('bus14')
G.add_node('bus15')
G.add_node('bus16')
G.add_node('bus17')
G.add_node('bus18')
G.add_node('bus19')
G.add_node('bus20')
G.add_node('bus21')
G.add_node('bus22')
G.add_node('bus23')
G.add_node('bus24')
G.add_node('bus25')
G.add_node('bus26')
G.add_node('bus27')
G.add_node('bus28')
G.add_node('bus29')
G.add_node('bus30', type='hydro',)
G.add_node('bus31', type='nuclear')
G.add_node('bus32', type='nuclear')
G.add_node('bus33', type='fossil')
G.add_node('bus34', type='fossil')
G.add_node('bus35', type='nuclear')
G.add_node('bus36', type='fossil')
G.add_node('bus37', type='nuclear')
G.add_node('bus38', type='nuclear')
G.add_node('bus39', type='interconnection')

G.add_edge('bus1', 'bus2' ,  weight=600 )
G.add_edge('bus1', 'bus39',  weight=1000)
G.add_edge('bus2', 'bus3',   weight=500 )
G.add_edge('bus2', 'bus25',  weight=500 )
G.add_edge('bus2', 'bus30',  weight=900 )
G.add_edge('bus3', 'bus4',   weight=500 )
G.add_edge('bus3', 'bus18',  weight=500 )
G.add_edge('bus4', 'bus5',   weight=600 )
G.add_edge('bus4', 'bus14',  weight=500 )
G.add_edge('bus5', 'bus6',   weight=1200)
G.add_edge('bus5', 'bus8',   weight=900 )
G.add_edge('bus6', 'bus7',   weight=900 )
G.add_edge('bus6', 'bus11',  weight=480 )
G.add_edge('bus6', 'bus31',  weight=1800)
G.add_edge('bus7', 'bus8',   weight=900 )
G.add_edge('bus8', 'bus9',   weight=900 )
G.add_edge('bus9', 'bus39',  weight=900 )
G.add_edge('bus10', 'bus11', weight=600 )
G.add_edge('bus10', 'bus13', weight=600 )
G.add_edge('bus10', 'bus32', weight=900 )
G.add_edge('bus12', 'bus11', weight=500 )
G.add_edge('bus12', 'bus13', weight=500 )
G.add_edge('bus13', 'bus14', weight=600 )
G.add_edge('bus14', 'bus15', weight=600 )
G.add_edge('bus15', 'bus16', weight=600 )
G.add_edge('bus16', 'bus17', weight=600 )
G.add_edge('bus16', 'bus19', weight=600 )
G.add_edge('bus16', 'bus21', weight=600 )
G.add_edge('bus16', 'bus24', weight=600 )
G.add_edge('bus17', 'bus18', weight=600 )
G.add_edge('bus17', 'bus27', weight=600 )
G.add_edge('bus19', 'bus20', weight=900 )
G.add_edge('bus19', 'bus33', weight=900 )
G.add_edge('bus20', 'bus34', weight=900 )
G.add_edge('bus21', 'bus22', weight=900 )
G.add_edge('bus22', 'bus23', weight=600 )
G.add_edge('bus22', 'bus35', weight=900 )
G.add_edge('bus23', 'bus24', weight=600 )
G.add_edge('bus23', 'bus36', weight=900 )
G.add_edge('bus25', 'bus26', weight=600 )
G.add_edge('bus25', 'bus37', weight=900 )
G.add_edge('bus26', 'bus27', weight=600 )
G.add_edge('bus26', 'bus28', weight=600 )
G.add_edge('bus26', 'bus29', weight=600 )
G.add_edge('bus28', 'bus29', weight=600 )
G.add_edge('bus29', 'bus38', weight=1200)

pos = nx.bfs_layout(G, start='bus39') 
#pos = nx.kamada_kawai_layout(G)
 


# nodes 
colormap = {
    'hydro': 'blue',
    'nuclear': 'green',
    'fossil': 'red',
    'interconnection': 'purple',
    'bus': 'gray'
}

node_types = nx.get_node_attributes(G, 'type', default='bus')
node_colors = [colormap.get(n) for n in node_types.values()]
node_labels = {n: G.nodes[n]['type'] if 'type' in G.nodes[n] else n for n in G.nodes()}

nx.draw_networkx_nodes(G, pos, 
                       node_color=node_colors, 
                       node_size=1000)

nx.draw_networkx_labels(G, pos, 
                        font_size=8, 
                        font_family="sans-serif",
                        labels=node_labels)
              

# edges

edge_red = [(u, v) for (u, v, d) in G.edges(data=True) if d["weight"] <= 500] 
edge_orange = [(u, v) for (u, v, d) in G.edges(data=True) if d["weight"] > 500 and d["weight"] <= 600]
edge_yellow = [(u, v) for (u, v, d) in G.edges(data=True) if d["weight"] > 600 and d["weight"] <= 1000]
edge_green = [(u, v) for (u, v, d) in G.edges(data=True) if d["weight"] > 1000]

nx.draw_networkx_edges(G, pos, edgelist=edge_green, width=5, alpha=1, edge_color="g", node_size=2000)
nx.draw_networkx_edges(G, pos, edgelist=edge_yellow, width=4, alpha=1, edge_color="y", node_size=2000)
nx.draw_networkx_edges(G, pos, edgelist=edge_orange, width=3, alpha=1, edge_color="orange", node_size=2000)
nx.draw_networkx_edges(G, pos, edgelist=edge_red, width=2, alpha=1, edge_color="r", node_size=2000)
    
edge_labels = nx.get_edge_attributes(G, "weight")
nx.draw_networkx_edge_labels(G, pos, edge_labels, font_size=6) 

ax = plt.gca()
ax.margins(0.08)
plt.axis("off")
plt.tight_layout()
plt.show()

